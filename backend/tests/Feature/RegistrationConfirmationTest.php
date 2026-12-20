<?php

namespace Tests\Feature;

use App\Mail\CourseRegistrationConfirmation;
use App\Models\Course;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class RegistrationConfirmationTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_registration_list_requires_firebase_admin_authentication(): void
    {
        $this->getJson('/api/admin/registrations')
            ->assertUnauthorized()
            ->assertJsonPath('error', 'Sign in with an administrator Firebase account.');
    }

    public function test_successful_registration_sends_a_confirmation_email(): void
    {
        Config::set('mail.default', 'smtp');
        Mail::fake();
        $course = Course::create([
            'slug' => 'python-fundamentals',
            'title' => 'Python Fundamentals',
            'instructor' => 'Course Instructor',
        ]);

        $response = $this->postJson('/api/registrations', [
            'name' => 'Taylor Learner',
            'email' => 'taylor@example.com',
            'courseSlug' => $course->slug,
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('emailSent', true)
            ->assertJsonPath('emailMessage', 'Confirmation email sent to taylor@example.com.');

        Mail::assertSent(CourseRegistrationConfirmation::class, function ($mail) use ($course) {
            return $mail->hasTo('taylor@example.com') && $mail->course->is($course);
        });
    }

    public function test_registration_succeeds_when_email_delivery_is_not_configured(): void
    {
        Config::set('mail.default', 'log');
        Mail::fake();
        $course = Course::create([
            'slug' => 'python-fundamentals',
            'title' => 'Python Fundamentals',
            'instructor' => 'Course Instructor',
        ]);

        $response = $this->postJson('/api/registrations', [
            'name' => 'Taylor Learner',
            'email' => 'taylor@example.com',
            'courseSlug' => $course->slug,
        ]);

        $response
            ->assertCreated()
            ->assertJsonPath('emailSent', false)
            ->assertJsonPath('emailMessage', 'Registration saved. Email delivery is not configured yet.');

        Mail::assertNothingSent();
    }
}
