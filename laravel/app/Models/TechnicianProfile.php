<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class TechnicianProfile extends Model
{
    protected $fillable = [
        'user_id', 'specialty', 'initials', 'coverage', 'coverage_detail', 'description',
        'rating', 'reviews_count', 'availability', 'verification', 'account_status',
        'reports_count', 'observation', 'tools', 'photos',
    ];

    protected function casts(): array
    {
        return [
            'tools' => 'array',
            'photos' => 'array',
            'rating' => 'float',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function documents(): HasMany
    {
        return $this->hasMany(TechnicianDocument::class);
    }

    public function serviceRequests(): HasMany
    {
        return $this->hasMany(ServiceRequest::class, 'technician_id');
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }
}
