<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Misma forma que el tipo `Specialist` de App.tsx. Recibe un TechnicianProfile con `user`. */
class SpecialistResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->user->code,
            'name' => $this->user->name,
            'initials' => $this->initials,
            'phone' => $this->user->phone,
            'email' => $this->user->email,
            'coverage' => $this->coverage_detail ?? $this->coverage,
            'specialty' => $this->specialty,
            'description' => $this->description,
            'rating' => $this->rating,
            'reviews' => $this->reviews_count,
            'status' => $this->availability,
            'tools' => $this->tools ?? [],
            'photos' => $this->photos ?? [],
        ];
    }
}
