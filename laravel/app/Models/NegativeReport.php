<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class NegativeReport extends Model
{
    protected $fillable = [
        'code', 'client_id', 'technician_profile_id', 'client_name', 'technician_name',
        'service_code', 'reason', 'priority', 'status', 'notes', 'reported_at',
    ];

    protected function casts(): array
    {
        return ['reported_at' => 'date'];
    }
}
