<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Misma forma que el tipo `TechnicianRecord` de App.tsx (panel de gerencia). */
class TechnicianRecordResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->user->code,
            'name' => $this->user->name,
            'email' => $this->user->email,
            'phone' => $this->user->phone,
            'specialty' => $this->specialty,
            'city' => $this->user->city,
            'coverage' => $this->coverage,
            'registeredAt' => $this->user->created_at?->toIso8601String(),
            'verification' => $this->verification,
            'account' => $this->account_status,
            'rating' => $this->rating,
            'reports' => $this->reports_count,
            'observation' => $this->observation ?? '',
            'documents' => $this->documents->map(fn ($d) => [
                'id' => $d->id,
                'name' => $d->name,
                'uploadedAt' => $d->uploaded_at?->toDateString() ?? '',
                'status' => $d->status,
                'required' => $d->required,
            ])->values(),
        ];
    }
}
