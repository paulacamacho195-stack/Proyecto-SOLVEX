<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\AuditEvent;
use App\Models\Service;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AuthController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'login' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $user = User::where('login_id', $data['login'])->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            return response()->json(['message' => 'Usuario o contraseña incorrectos.'], 422);
        }

        if ($user->status === 'Suspendido') {
            return response()->json(['message' => 'Tu cuenta está suspendida. Contacta a soporte.'], 403);
        }

        $user->forceFill(['last_access_at' => now()])->save();

        return response()->json([
            'token' => $user->createToken('solvex')->plainTextToken,
            'user' => new UserResource($user),
        ]);
    }

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'role' => ['required', Rule::in([User::ROLE_CLIENTE, User::ROLE_TECNICO])],
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'phone' => ['nullable', 'string', 'max:30', Rule::requiredIf($request->input('role') === User::ROLE_TECNICO)],
            'specialty' => [Rule::requiredIf($request->input('role') === User::ROLE_TECNICO), 'nullable', Rule::in(Service::pluck('name')->all())],
            'password' => ['required', 'string', 'min:8'],
        ], [
            'name.required' => 'Escribe tu nombre completo.',
            'email.required' => 'Escribe tu correo electrónico.',
            'email.email' => 'Escribe un correo electrónico válido.',
            'email.unique' => 'Este correo ya está registrado.',
            'phone.required' => 'El teléfono es obligatorio para técnicos.',
            'specialty.required' => 'Selecciona una especialidad.',
            'specialty.in' => 'La especialidad seleccionada no es válida.',
            'password.required' => 'Escribe una contraseña.',
            'password.min' => 'La contraseña debe tener al menos 8 caracteres.',
        ]);

        $user = DB::transaction(function () use ($data) {
            $prefix = $data['role'] === User::ROLE_CLIENTE ? 'CLI' : 'TEC';
            do {
                $code = $prefix.'-'.random_int(100000, 999999);
            } while (User::where('code', $code)->orWhere('login_id', $code)->exists());

            $user = User::create([
                'login_id' => $code,
                'code' => $code,
                'name' => $data['name'],
                'email' => $data['email'],
                'phone' => $data['phone'] ?? null,
                'password' => $data['password'],
                'role' => $data['role'],
                'status' => 'Activo',
                'city' => 'Bogotá',
            ]);

            if ($data['role'] === User::ROLE_TECNICO) {
                $profile = $user->technicianProfile()->create([
                    'specialty' => $data['specialty'],
                    'initials' => $this->initials($data['name']),
                    'coverage' => 'Ciudad Bolívar',
                    'verification' => 'Pendiente',
                    'account_status' => 'Pendiente de activación',
                ]);
                foreach (['Documento de identidad', 'Certificado profesional'] as $name) {
                    $profile->documents()->create([
                        'name' => $name, 'uploaded_at' => now()->toDateString(), 'status' => 'Pendiente', 'required' => true,
                    ]);
                }
            }

            AuditEvent::log(
                $data['role'] === User::ROLE_CLIENTE ? 'Nuevo cliente registrado' : 'Nuevo técnico registrado',
                $code,
                $data['role'] === User::ROLE_CLIENTE ? 'Activo' : 'Pendiente',
                $user->id,
            );

            return $user;
        });

        return response()->json(['user' => new UserResource($user), 'assignedUser' => $user->code], 201);
    }

    /** Valida una cuenta y devuelve el correo enmascarado (recuperación de contraseña simulada). */
    public function recover(Request $request): JsonResponse
    {
        $data = $request->validate(['login' => ['required', 'string']]);

        $user = User::where('login_id', trim($data['login']))->first();

        if (! $user) {
            return response()->json(['message' => 'No encontramos una cuenta asociada a esa identificación.'], 404);
        }

        [$local, $domain] = explode('@', $user->email, 2);
        $start = Str::substr($local, 0, min(2, Str::length($local)));
        $masked = $start.str_repeat('*', max(3, Str::length($local) - Str::length($start))).'@'.$domain;

        return response()->json(['email' => $masked]);
    }

    public function me(Request $request): UserResource
    {
        return new UserResource($request->user());
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['message' => 'Sesión cerrada.']);
    }

    private function initials(string $name): string
    {
        return Str::upper(collect(preg_split('/\s+/', trim($name)))->filter()->take(2)->map(fn ($p) => Str::substr($p, 0, 1))->implode(''));
    }
}
