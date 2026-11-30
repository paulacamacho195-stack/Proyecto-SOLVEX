<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TechnicianDocument extends Model
{
    protected $fillable = ['technician_profile_id', 'name', 'file_path', 'uploaded_at', 'status', 'required'];

    protected function casts(): array
    {
        return ['uploaded_at' => 'date', 'required' => 'boolean'];
    }

    public function technicianProfile(): BelongsTo
    {
        return $this->belongsTo(TechnicianProfile::class);
    }
}
