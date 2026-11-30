<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Misma forma que el tipo `ClientRecord` de App.tsx. Requiere withCount de solicitudes. */
class ClientRecordResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->code,
            'name' => $this->name,
            'email' => $this->email,
            'registeredAt' => $this->created_at?->toIso8601String(),
            'lastAccess' => $this->last_access_at?->toIso8601String(),
            'status' => $this->status,
            'city' => $this->city,
            'requests' => (int) ($this->service_requests_count ?? 0),
            'completed' => (int) ($this->completed_requests_count ?? 0),
        ];
    }
}
