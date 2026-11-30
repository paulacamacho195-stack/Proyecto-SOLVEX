<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class AuditEvent extends Model
{
    protected $fillable = ['code', 'user_id', 'event_type', 'record', 'status', 'occurred_at'];

    protected function casts(): array
    {
        return ['occurred_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** Registra un evento en el historial de actividad. */
    public static function log(string $type, string $record, string $status, ?int $userId = null): self
    {
        return static::create([
            'code' => 'AUD-'.now()->format('YmdHisv').random_int(10, 99),
            'user_id' => $userId,
            'event_type' => $type,
            'record' => $record,
            'status' => $status,
            'occurred_at' => now(),
        ]);
    }
}
