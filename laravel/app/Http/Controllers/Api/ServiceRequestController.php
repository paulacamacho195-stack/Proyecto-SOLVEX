<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ServiceRequestResource;
use App\Models\AuditEvent;
use App\Models\ChatMessage;
use App\Models\Service;
use App\Models\ServiceRequest;
use App\Models\TechnicianProfile;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class ServiceRequestController extends Controller
{
    private const WITH = ['client', 'technician.user', 'photos', 'messages'];

    /** Cliente: sus solicitudes · Técnico: las asignadas · Gerente: todas. */
    public function index(Request $request)
    {
        $user = $request->user();
        $query = ServiceRequest::with(self::WITH)->orderByDesc('id');

        if ($user->role === User::ROLE_CLIENTE) {
            $query->where('client_id', $user->id);
        } elseif ($user->role === User::ROLE_TECNICO) {
            $query->where('technician_id', optional($user->technicianProfile)->id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        return ServiceRequestResource::collection($query->get());
    }

    public function store(Request $request): JsonResponse
    {
        abort_unless($request->user()->role === User::ROLE_CLIENTE, 403, 'Solo los clientes pueden crear solicitudes.');

        $data = $request->validate([
            'technician' => ['required', 'string', Rule::exists('users', 'code')->where('role', User::ROLE_TECNICO)],
            'service' => ['required', Rule::in(Service::pluck('name')->all())],
            'description' => ['required', 'string', 'min:10', 'max:3000'],
            'address' => ['required', 'string', 'max:255'],
            'location' => ['required', 'array', 'size:2'],
            'location.0' => ['numeric', 'between:-90,90'],
            'location.1' => ['numeric', 'between:-180,180'],
            'contact_phone' => ['nullable', 'string', 'max:30'],
            'contact_email' => ['nullable', 'email', 'max:255'],
            'group_id' => ['nullable', 'string', 'max:30'],
            'photos' => ['nullable', 'array', 'max:10'],
            'photos.*' => ['string'],
        ]);

        $serviceRequest = DB::transaction(function () use ($request, $data) {
            $technicianId = TechnicianProfile::whereHas('user', fn ($q) => $q->where('code', $data['technician']))->value('id');
            $code = sprintf('SVX-%s-%04d', now()->year, 152 + (int) ServiceRequest::max('id'));

            $serviceRequest = ServiceRequest::create([
                'code' => $code,
                'group_id' => $data['group_id'] ?? $code,
                'client_id' => $request->user()->id,
                'technician_id' => $technicianId,
                'service' => $data['service'],
                'description' => $data['description'],
                'address' => $data['address'],
                'latitude' => $data['location'][0],
                'longitude' => $data['location'][1],
                'contact_phone' => $data['contact_phone'] ?? $request->user()->phone,
                'contact_email' => $data['contact_email'] ?? $request->user()->email,
                'status' => 'Pendiente de revisión',
            ]);

            foreach ($data['photos'] ?? [] as $url) {
                $serviceRequest->photos()->create(['url' => $url]);
            }

            AuditEvent::log('Solicitud recibida', $code, 'Pendiente', $request->user()->id);

            return $serviceRequest;
        });

        return (new ServiceRequestResource($serviceRequest->load(self::WITH)))->response()->setStatusCode(201);
    }

    public function show(Request $request, string $code): ServiceRequestResource
    {
        return new ServiceRequestResource($this->findFor($request, $code));
    }

    /** Cambia el estado (aceptar, rechazar, cancelar, finalizar...). */
    public function updateStatus(Request $request, string $code): ServiceRequestResource
    {
        $data = $request->validate(['status' => ['required', Rule::in(ServiceRequest::STATUSES)]]);

        $serviceRequest = $this->findFor($request, $code);
        $serviceRequest->update(['status' => $data['status']]);

        AuditEvent::log('Solicitud actualizada', $serviceRequest->code, $data['status'], $request->user()->id);

        return new ServiceRequestResource($serviceRequest->fresh(self::WITH));
    }

    /** El cliente deja su opinión cuando el servicio está finalizado. */
    public function feedback(Request $request, string $code): ServiceRequestResource
    {
        abort_unless($request->user()->role === User::ROLE_CLIENTE, 403);
        $data = $request->validate(['feedback' => ['required', 'string', 'max:2000']]);

        $serviceRequest = $this->findFor($request, $code);
        $serviceRequest->update(['feedback' => $data['feedback']]);

        return new ServiceRequestResource($serviceRequest->fresh(self::WITH));
    }

    /** Mensaje de chat entre cliente y técnico. */
    public function storeMessage(Request $request, string $code): JsonResponse
    {
        $user = $request->user();
        abort_unless(in_array($user->role, [User::ROLE_CLIENTE, User::ROLE_TECNICO], true), 403);

        $data = $request->validate([
            'text' => ['required', 'string', 'max:2000'],
            'attachment' => ['nullable', 'string'],
        ]);

        $serviceRequest = $this->findFor($request, $code);

        ChatMessage::create([
            'service_request_id' => $serviceRequest->id,
            'user_id' => $user->id,
            'sender_role' => $user->role,
            'body' => $data['text'],
            'attachment' => $data['attachment'] ?? null,
        ]);

        return (new ServiceRequestResource($serviceRequest->fresh(self::WITH)))->response()->setStatusCode(201);
    }

    /** Busca la solicitud y verifica que el usuario participe en ella (o sea gerente). */
    private function findFor(Request $request, string $code): ServiceRequest
    {
        $serviceRequest = ServiceRequest::with(self::WITH)->where('code', $code)->firstOrFail();
        $user = $request->user();

        $allowed = match ($user->role) {
            User::ROLE_GERENTE => true,
            User::ROLE_CLIENTE => $serviceRequest->client_id === $user->id,
            User::ROLE_TECNICO => $serviceRequest->technician_id === optional($user->technicianProfile)->id,
            default => false,
        };

        abort_unless($allowed, 403, 'No tienes acceso a esta solicitud.');

        return $serviceRequest;
    }
}
