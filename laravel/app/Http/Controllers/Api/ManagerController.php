<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ClientRecordResource;
use App\Http\Resources\TechnicianRecordResource;
use App\Models\AuditEvent;
use App\Models\NegativeReport;
use App\Models\ServiceRequest;
use App\Models\TechnicianDocument;
use App\Models\TechnicianProfile;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Endpoints del panel de gerencia (solo rol "gerente"). */
class ManagerController extends Controller
{
    /** Tarjetas de estadísticas del Dashboard. */
    public function dashboard(): JsonResponse
    {
        $clients = User::where('role', User::ROLE_CLIENTE);
        $techs = TechnicianProfile::query();

        return response()->json([
            'clients' => [
                'total' => (clone $clients)->count(),
                'active' => (clone $clients)->where('status', 'Activo')->count(),
                'inactive' => (clone $clients)->where('status', 'Inactivo')->count(),
                'suspended' => (clone $clients)->where('status', 'Suspendido')->count(),
            ],
            'technicians' => [
                'activeVerified' => (clone $techs)->where('account_status', 'Activo')->where('verification', 'Aprobado')->count(),
                'pendingVerification' => (clone $techs)->whereIn('verification', ['Pendiente', 'En revisión'])->count(),
                'rejected' => (clone $techs)->where('verification', 'Rechazado')->count(),
            ],
            'requests' => [
                'received' => ServiceRequest::count(),
                'pendingAssignment' => ServiceRequest::where('status', 'Pendiente de revisión')->count(),
                'inProgress' => ServiceRequest::whereIn('status', ['En conversación', 'Pendiente de confirmación', 'Aceptada', 'En proceso'])->count(),
                'finished' => ServiceRequest::where('status', 'Finalizada')->count(),
            ],
            'reports' => [
                'total' => NegativeReport::count(),
                'toReview' => NegativeReport::where('status', '!=', 'Resuelto')->count(),
                'resolved' => NegativeReport::where('status', 'Resuelto')->count(),
            ],
        ]);
    }

    /* ---------------------------- Clientes ---------------------------- */

    public function clients(Request $request)
    {
        $query = User::where('role', User::ROLE_CLIENTE)
            ->withCount([
                'serviceRequests',
                'serviceRequests as completed_requests_count' => fn ($q) => $q->where('status', 'Finalizada'),
            ])
            ->orderByDesc('created_at');

        if ($request->filled('status') && $request->status !== 'Todos') {
            $query->where('status', $request->status);
        }
        if ($request->filled('search')) {
            $term = '%'.$request->search.'%';
            $query->where(fn ($q) => $q->where('name', 'like', $term)->orWhere('email', 'like', $term)->orWhere('code', 'like', $term));
        }

        return ClientRecordResource::collection($query->get());
    }

    public function updateClient(Request $request, string $code): ClientRecordResource
    {
        $data = $request->validate(['status' => ['required', Rule::in(['Activo', 'Inactivo', 'Suspendido'])]]);

        $client = User::where('role', User::ROLE_CLIENTE)->where('code', $code)->firstOrFail();
        $client->update(['status' => $data['status']]);
        AuditEvent::log('Cliente actualizado', $client->code, $data['status'], $request->user()->id);

        return new ClientRecordResource($client->loadCount([
            'serviceRequests',
            'serviceRequests as completed_requests_count' => fn ($q) => $q->where('status', 'Finalizada'),
        ]));
    }

    /* ---------------------------- Técnicos ---------------------------- */

    public function technicians(Request $request)
    {
        $query = TechnicianProfile::with(['user', 'documents'])->orderByDesc('id');

        if ($request->filled('filter') && $request->filter !== 'Todos') {
            $query->where(fn ($q) => $q->where('verification', $request->filter)->orWhere('specialty', $request->filter));
        }
        if ($request->filled('search')) {
            $term = '%'.$request->search.'%';
            $query->whereHas('user', fn ($q) => $q->where('name', 'like', $term)->orWhere('email', 'like', $term)->orWhere('code', 'like', $term));
        }

        return TechnicianRecordResource::collection($query->get());
    }

    public function technician(string $code): TechnicianRecordResource
    {
        return new TechnicianRecordResource($this->profile($code));
    }

    /** Aprobar / rechazar verificación, activar o suspender cuenta, dejar observaciones. */
    public function updateTechnician(Request $request, string $code): TechnicianRecordResource
    {
        $data = $request->validate([
            'verification' => ['sometimes', Rule::in(['Pendiente', 'En revisión', 'Aprobado', 'Rechazado'])],
            'account' => ['sometimes', Rule::in(['Pendiente de activación', 'Activo', 'Suspendido', 'Inactivo'])],
            'observation' => ['sometimes', 'nullable', 'string', 'max:2000'],
        ]);

        $profile = $this->profile($code);

        $attributes = [];
        if (isset($data['verification'])) {
            $attributes['verification'] = $data['verification'];
        }
        if (isset($data['account'])) {
            $attributes['account_status'] = $data['account'];
        }
        if (array_key_exists('observation', $data)) {
            $attributes['observation'] = $data['observation'];
        }
        $profile->update($attributes);

        if (isset($data['verification'])) {
            AuditEvent::log('Verificación de técnico', $code, $data['verification'], $request->user()->id);
        }
        if (isset($data['account'])) {
            AuditEvent::log('Cuenta de técnico', $code, $data['account'], $request->user()->id);
        }

        return new TechnicianRecordResource($profile->fresh(['user', 'documents']));
    }

    public function updateDocument(Request $request, string $code, TechnicianDocument $document): TechnicianRecordResource
    {
        $data = $request->validate(['status' => ['required', Rule::in(['Pendiente', 'Válido', 'Ilegible o incompleto'])]]);

        $profile = $this->profile($code);
        abort_unless($document->technician_profile_id === $profile->id, 404);

        $document->update(['status' => $data['status']]);
        AuditEvent::log('Documento revisado', $code, $data['status'], $request->user()->id);

        return new TechnicianRecordResource($profile->fresh(['user', 'documents']));
    }

    /* ----------------------- Reportes e historial ---------------------- */

    public function reports(): JsonResponse
    {
        return response()->json(NegativeReport::orderByDesc('reported_at')->orderByDesc('id')->get()->map(fn ($r) => $this->formatReport($r)));
    }

    public function updateReport(Request $request, string $code): JsonResponse
    {
        $data = $request->validate([
            'status' => ['sometimes', Rule::in(['Nuevo', 'En revisión', 'Resuelto'])],
            'priority' => ['sometimes', Rule::in(['Alta', 'Media', 'Baja'])],
            'notes' => ['sometimes', 'nullable', 'string', 'max:2000'],
        ]);

        $report = NegativeReport::where('code', $code)->firstOrFail();
        $report->update($data);

        if (isset($data['status'])) {
            AuditEvent::log('Reporte negativo actualizado', $code, $data['status'], $request->user()->id);
        }

        return response()->json($this->formatReport($report));
    }

    public function audit(): JsonResponse
    {
        return response()->json(AuditEvent::orderByDesc('occurred_at')->orderByDesc('id')->limit(200)->get()->map(fn ($e) => [
            'id' => $e->code,
            'date' => $e->occurred_at?->toIso8601String(),
            'type' => $e->event_type,
            'record' => $e->record,
            'status' => $e->status,
        ]));
    }

    private function profile(string $code): TechnicianProfile
    {
        return TechnicianProfile::with(['user', 'documents'])
            ->whereHas('user', fn ($q) => $q->where('code', $code))
            ->firstOrFail();
    }

    private function formatReport(NegativeReport $r): array
    {
        return [
            'id' => $r->code,
            'date' => $r->reported_at?->toDateString(),
            'client' => $r->client_name,
            'technician' => $r->technician_name,
            'service' => $r->service_code,
            'reason' => $r->reason,
            'priority' => $r->priority,
            'status' => $r->status,
            'notes' => $r->notes ?? '',
        ];
    }
}
