<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('technician_profile_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('service_request_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('author_name', 120);
            $table->string('initials', 4)->nullable();
            $table->unsignedTinyInteger('rating');
            $table->string('title')->nullable();
            $table->text('comment');
            $table->timestamps();
        });

        // PQR: peticiones, quejas y reclamos.
        Schema::create('complaints', function (Blueprint $table) {
            $table->id();
            $table->string('code', 30)->unique();                     // PQR-2025-0185
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('type', 30)->default('Queja');
            $table->string('order_number', 30)->nullable();
            $table->string('subject');
            $table->text('details');
            $table->string('status', 20)->default('Recibido');        // Recibido | En revisión | Resuelto
            $table->timestamps();
        });

        Schema::create('negative_reports', function (Blueprint $table) {
            $table->id();
            $table->string('code', 20)->unique();                     // REP-0081
            $table->foreignId('client_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignId('technician_profile_id')->nullable()->constrained()->nullOnDelete();
            $table->string('client_name', 120);
            $table->string('technician_name', 120);
            $table->string('service_code', 30)->index();
            $table->string('reason');
            $table->string('priority', 10)->default('Media');         // Alta | Media | Baja
            $table->string('status', 20)->default('Nuevo');           // Nuevo | En revisión | Resuelto
            $table->text('notes')->nullable();
            $table->date('reported_at');
            $table->timestamps();
        });

        Schema::create('audit_events', function (Blueprint $table) {
            $table->id();
            $table->string('code', 30)->unique();                     // AUD-101
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->string('event_type');
            $table->string('record', 40);
            $table->string('status', 30);
            $table->timestamp('occurred_at')->useCurrent();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('audit_events');
        Schema::dropIfExists('negative_reports');
        Schema::dropIfExists('complaints');
        Schema::dropIfExists('reviews');
    }
};
