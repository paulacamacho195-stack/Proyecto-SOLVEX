<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/** @extends Factory<User> */
class UserFactory extends Factory
{
    protected $model = User::class;

    protected static ?string $password;

    public function definition(): array
    {
        $code = 'CLI-'.fake()->unique()->numerify('######');

        return [
            'login_id' => $code,
            'code' => $code,
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'phone' => fake()->numerify('3## ### ####'),
            'password' => static::$password ??= Hash::make('password'),
            'role' => User::ROLE_CLIENTE,
            'status' => 'Activo',
            'city' => 'Bogotá',
            'email_verified_at' => now(),
            'remember_token' => Str::random(10),
        ];
    }
}
