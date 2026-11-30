<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ServiceRequest extends Model
{
    public const STATUSES = [
        'Pendiente de revisión',
        'En conversación',
        'Pendiente de confirmación',
        'Aceptada',
        'En proceso',
        'Finalizada',
        'Rechazada o cancelada',
    ];

    protected $fillable = [
        'code', 'group_id', 'client_id', 'technician_id', 'service', 'description', 'address',
        'latitude', 'longitude', 'contact_phone', 'contact_email', 'status', 'feedback',
    ];

    protected function casts(): array
    {
        return ['latitude' => 'float', 'longitude' => 'float'];
    }

    public function client(): BelongsTo
    {
        return $this->belongsTo(User::class, 'client_id');
    }

    public function technician(): BelongsTo
    {
        return $this->belongsTo(TechnicianProfile::class, 'technician_id');
    }

    public function photos(): HasMany
    {
        return $this->hasMany(ServiceRequestPhoto::class);
    }

    public function messages(): HasMany
    {
        return $this->hasMany(ChatMessage::class)->orderBy('id');
    }
}
