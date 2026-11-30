<?php

namespace Tests\Feature;

use Tests\TestCase;

class ExampleTest extends TestCase
{
    public function test_the_application_returns_a_successful_response(): void
    {
        // No requiere haber compilado el frontend (npm run build).
        $this->withoutVite();

        $this->get('/')->assertStatus(200);
    }
}
