<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class GeolocationTest extends TestCase
{
    use RefreshDatabase;

    public function test_guest_must_log_in_to_view_the_geolocation_demo(): void
    {
        $this->get(route('profile.edit'))
            ->assertRedirect(route('login'));
    }

    public function test_authenticated_user_can_open_the_geolocation_demo(): void
    {
        $this->actingAs(User::factory()->create())
            ->get(route('profile.edit'))
            ->assertOk()
            ->assertSee('Prueba de geolocalización')
            ->assertSee('Obtener mi ubicación')
            ->assertSee('navigator.geolocation', false)
            ->assertSee('no se guardan ni se envían');
    }
}
