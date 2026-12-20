<?php

namespace App\Mail;

use App\Models\Course;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class CourseRegistrationConfirmation extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public string $learnerName,
        public Course $course,
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: "You're registered for {$this->course->title}",
        );
    }

    public function content(): Content
    {
        $frontendUrl = rtrim(config('app.frontend_url', config('app.url')), '/');

        return new Content(
            markdown: 'emails.course-registration-confirmation',
            with: [
                'learnerName' => $this->learnerName,
                'courseTitle' => $this->course->title,
                'courseUrl' => "{$frontendUrl}/courses/{$this->course->slug}/lessons",
            ],
        );
    }
}
