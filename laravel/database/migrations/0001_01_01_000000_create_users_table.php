<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Cuentas de la plataforma: clientes, técnicos y gerentes.
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('login_id', 30)->unique();          // usuario con el que se inicia sesión (cédula o código asignado)
            $table->string('code', 20)->unique();              // CLI-0101, TEC-0241, GER-0001
            $table->string('name');
            $table->string('email')->unique();
            $table->string('phone', 30)->nullable();
            $table->string('password');
            $table->string('role', 20)->index();               // cliente | técnico | gerente
            $table->string('status', 20)->default('Activo');   // Activo | Inactivo | Suspendido
            $table->string('city', 80)->default('Bogotá');
            $table->timestamp('email_verified_at')->nullable();
            $table->timestamp('last_access_at')->nullable();
            $table->rememberToken();
            $table->timestamps();
        });

        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('sessions', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->foreignId('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sessions');
        Schema::dropIfExists('password_reset_tokens');
        Schema::dropIfExists('users');
    }
};
