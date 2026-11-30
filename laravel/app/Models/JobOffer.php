<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class JobOffer extends Model
{
    protected $fillable = [
        'category', 'address', 'description', 'availability', 'schedule',
        'latitude', 'longitude', 'rating', 'reviews_count', 'latest_review',
    ];

    protected function casts(): array
    {
        return ['latitude' => 'float', 'longitude' => 'float', 'rating' => 'float'];
    }
}
