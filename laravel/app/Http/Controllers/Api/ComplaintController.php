<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Complaint;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ComplaintController extends Controller
{
    private function format(Complaint $c): array
    {
        return [
            'id' => $c->code,
            'type' => $c->type,
            'subject' => $c->subject,
            'order' => $c->order_number,
            'status' => $c->status,
            'date' => $c->created_at?->toIso8601String(),
        ];
    }

    /** "Mis radicados": PQR del usuario (el gerente ve todos). */
    public function index(Request $request): JsonResponse
    {
        $query = Complaint::orderByDesc('id');

        if ($request->user()->role !== User::ROLE_GERENTE) {
            $query->where('user_id', $request->user()->id);
        }

        return response()->json($query->get()->map(fn ($c) => $this->format($c)));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'type' => ['required', Rule::in(['Petición', 'Queja', 'Reclamo', 'Sugerencia'])],
            'order' => ['nullable', 'string', 'max:30'],
            'subject' => ['required', 'string', 'max:255'],
            'details' => ['required', 'string', 'max:5000'],
        ]);

        $complaint = Complaint::create([
            'code' => sprintf('PQR-%s-%04d', now()->year, 185 + (int) Complaint::max('id')),
            'user_id' => $request->user()->id,
            'type' => $data['type'],
            'order_number' => $data['order'] ?? null,
            'subject' => $data['subject'],
            'details' => $data['details'],
            'status' => 'Recibido',
        ]);

        return response()->json($this->format($complaint), 201);
    }

    /** Solo gerencia: cambia el estado del radicado. */
    public function updateStatus(Request $request, string $code): JsonResponse
    {
        $data = $request->validate(['status' => ['required', Rule::in(['Recibido', 'En revisión', 'Resuelto'])]]);

        $complaint = Complaint::where('code', $code)->firstOrFail();
        $complaint->update(['status' => $data['status']]);

        return response()->json($this->format($complaint));
    }
}
