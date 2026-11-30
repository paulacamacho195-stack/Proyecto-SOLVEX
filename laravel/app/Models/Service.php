<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Service extends Model
{
    protected $fillable = ['name', 'description', 'items', 'image_url', 'image_alt'];

    protected function casts(): array
    {
        return ['items' => 'array'];
    }
}
