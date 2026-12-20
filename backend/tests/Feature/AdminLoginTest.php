<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminLoginTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_can_login_and_access_protected_routes(): void
    {
        config([
            'admin.email' => 'kimhengloy123@gmail.com',
            'admin.password' => 'Admin@Study2026',
        ]);

        $login = $this->postJson('/api/admin/login', [
            'email' => 'kimhengloy123@gmail.com',
            'password' => 'Admin@Study2026',
        ])->assertOk()
            ->assertJsonPath('admin.username', 'kimhengloy123@gmail.com');

        $token = $login->json('token');
        $this->assertNotEmpty($token);

        $this->withToken($token)
            ->getJson('/api/admin/session')
            ->assertOk()
            ->assertJsonPath('admin.username', 'kimhengloy123@gmail.com');

        $this->withToken($token)
            ->getJson('/api/admin/registrations')
            ->assertOk();
    }

    public function test_admin_login_rejects_wrong_password(): void
    {
        config([
            'admin.email' => 'kimhengloy123@gmail.com',
            'admin.password' => 'Admin@Study2026',
        ]);

        $this->postJson('/api/admin/login', [
            'email' => 'kimhengloy123@gmail.com',
            'password' => 'wrong-password',
        ])->assertUnauthorized();
    }

    public function test_registration_writes_csv_file_and_admin_can_export_csv(): void
    {
        config([
            'admin.email' => 'kimhengloy123@gmail.com',
            'admin.password' => 'Admin@Study2026',
            'mail.default' => 'array',
        ]);

        \App\Models\Course::create([
            'slug' => 'mysql-database-mastery',
            'title' => 'MySQL Database Mastery',
            'instructor' => 'Norn Kimheng',
        ]);

        $this->postJson('/api/registrations', [
            'name' => 'Sokha Dara',
            'email' => 'sokha@example.com',
            'courseSlug' => 'mysql-database-mastery',
        ])->assertCreated();

        $csvPath = storage_path(\App\Http\Controllers\Api\RegistrationController::CSV_RELATIVE_PATH);
        $this->assertFileExists($csvPath);
        $fileContent = file_get_contents($csvPath) ?: '';
        $this->assertStringContainsString('Sokha Dara', $fileContent);
        $this->assertStringContainsString('MySQL Database Mastery', $fileContent);

        $token = $this->postJson('/api/admin/login', [
            'email' => 'kimhengloy123@gmail.com',
            'password' => 'Admin@Study2026',
        ])->json('token');

        $export = $this->withToken($token)
            ->get('/api/admin/registrations/export')
            ->assertOk();

        $this->assertStringContainsString('text/csv', (string) $export->headers->get('Content-Type'));
        $this->assertStringContainsString('Sokha Dara', (string) $export->getContent());
    }
}
