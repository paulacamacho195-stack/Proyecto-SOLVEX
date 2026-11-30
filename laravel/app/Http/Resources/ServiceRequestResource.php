<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Misma forma que el tipo `ServiceRequest` de App.tsx. */
class ServiceRequestResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->code,
            'groupId' => $this->group_id,
            'clientName' => $this->client?->name,
            'technicianId' => $this->technician?->user?->code,
            'technicianName' => $this->technician?->user?->name,
            'service' => $this->service,
            'description' => $this->description,
            'address' => $this->address,
            'location' => [$this->latitude, $this->longitude],
            'contactPhone' => $this->contact_phone,
            'contactEmail' => $this->contact_email,
            'createdAt' => $this->created_at?->toIso8601String(),
            'photos' => $this->photos->pluck('url')->values(),
            'status' => $this->status,
            'messages' => $this->messages->map(fn ($m) => [
                'id' => (string) $m->id,
                'sender' => $m->sender_role,
                'text' => $m->body,
                'time' => $m->created_at?->toIso8601String(),
                'attachment' => $m->attachment,
            ])->values(),
            'feedback' => $this->feedback,
        ];
    }
}
