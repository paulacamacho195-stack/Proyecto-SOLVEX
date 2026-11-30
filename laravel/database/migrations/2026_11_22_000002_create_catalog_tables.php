<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Categorías de servicio que se muestran en la página de inicio.
        Schema::create('services', function (Blueprint $table) {
            $table->id();
            $table->string('name', 60)->unique();      // Electricidad | Gas | Cerrajería
            $table->string('description');
            $table->json('items');                      // lista de servicios incluidos
            $table->string('image_url', 500)->nullable();
            $table->string('image_alt')->nullable();
            $table->timestamps();
        });

        // Perfil extendido de los usuarios con rol "técnico".
        Schema::create('technician_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('specialty', 60)->index();
            $table->string('initials', 4)->nullable();
            $table->string('coverage')->default('Ciudad Bolívar');
            $table->string('coverage_detail')->nullable();      // texto largo del catálogo ("... y barrios cercanos")
            $table->text('description')->nullable();
            $table->decimal('rating', 2, 1)->nullable();
            $table->unsignedInteger('reviews_count')->default(0);
            $table->string('availability', 20)->default('Disponible');       // Disponible | En Ruta | Ocupado
            $table->string('verification', 20)->default('Pendiente')->index(); // Pendiente | En revisión | Aprobado | Rechazado
            $table->string('account_status', 40)->default('Pendiente de activación'); // Pendiente de activación | Activo | Suspendido | Inactivo
            $table->unsignedInteger('reports_count')->default(0);
            $table->text('observation')->nullable();
            $table->json('tools')->nullable();
            $table->json('photos')->nullable();
            $table->timestamps();
        });

        Schema::create('technician_documents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('technician_profile_id')->constrained()->cascadeOnDelete();
            $table->string('name');                                   // Documento de identidad | Certificado profesional
            $table->string('file_path')->nullable();                  // PDF subido
            $table->date('uploaded_at')->nullable();
            $table->string('status', 30)->default('Pendiente');       // Pendiente | Válido | Ilegible o incompleto
            $table->boolean('required')->default(true);
            $table->timestamps();
        });

        // Ofertas de trabajo que se dibujan en el mapa.
        Schema::create('job_offers', function (Blueprint $table) {
            $table->id();
            $table->string('category', 60);
            $table->string('address');
            $table->text('description');
            $table->string('availability', 20)->default('Disponible');
            $table->string('schedule')->nullable();                   // "Hoy, 2:00–5:00 p. m."
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->decimal('rating', 2, 1)->default(0);
            $table->unsignedInteger('reviews_count')->default(0);
            $table->string('latest_review')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('job_offers');
        Schema::dropIfExists('technician_documents');
        Schema::dropIfExists('technician_profiles');
        Schema::dropIfExists('services');
    }
};
