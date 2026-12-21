<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Http\Middleware\RequireFirebaseAdmin;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class CourseLessonsTest extends TestCase
{
    use RefreshDatabase;

    public function test_seeded_courses_include_beginner_lesson_details_code_data_and_images(): void
    {
        $this->seed(DatabaseSeeder::class);

        $response = $this->getJson('/api/courses')->assertOk();
        $courses = collect($response->json());

        $this->assertCount(11, $courses);

        foreach ($courses as $course) {
            $this->assertNotEmpty($course['lessons']);
            $this->assertCount(count($course['lessons']), $course['lessonDetails']);

            foreach ($course['lessonDetails'] as $detail) {
                $this->assertNotEmpty($detail['title']);
                $this->assertNotEmpty($detail['duration']);
                $this->assertNotEmpty($detail['summary']);
                $this->assertNotEmpty($detail['keyPoints']);
                $this->assertNotEmpty($detail['practice']);
                $this->assertNotEmpty($detail['example']);
                $this->assertIsArray($detail['sampleData']);
                $this->assertNotEmpty($detail['sampleData']['headers']);
                $this->assertNotEmpty($detail['sampleData']['rows']);
                $this->assertNotEmpty($detail['sampleData']['output']);
                $this->assertStringStartsWith('/images/lessons/', (string) $detail['image']);
                $this->assertNotEmpty($detail['imageAlt']);
            }
        }
    }

    public function test_seeder_backfills_missing_details_for_existing_courses(): void
    {
        $course = Course::create([
            'slug' => 'data-science',
            'title' => 'Data Science',
            'instructor' => 'Norn Kimheng',
        ]);
        $course->lessons()->create([
            'position' => 0,
            'title' => 'What data science is and how it answers questions',
        ]);

        $this->seed(DatabaseSeeder::class);

        $lesson = $course->lessons()->first();
        $this->assertNotNull($lesson);
        $this->assertSame('15 min', $lesson->duration);
        $this->assertNotNull($lesson->summary);
        $this->assertIsArray($lesson->key_points);
        $this->assertNotEmpty($lesson->key_points);
        $this->assertIsArray($lesson->sample_data);
        $this->assertSame('/images/lessons/data-science-workflow.svg', $lesson->image);
    }

    public function test_admin_can_upload_lesson_image_and_video(): void
    {
        $this->withoutMiddleware(RequireFirebaseAdmin::class);
        Storage::fake('public');

        $response = $this->post('/api/courses', [
            'title' => 'Intro Course',
            'author' => 'Course Instructor',
            'lessons' => ['Introduction'],
            'lessonDetails' => [[
                'title' => 'Introduction',
                'imageFile' => UploadedFile::fake()->createWithContent(
                    'lesson.png',
                    base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/rQAAAABJRU5ErkJggg==', true),
                ),
                'videoFile' => UploadedFile::fake()->create('lesson.mp4', 100, 'video/mp4'),
            ]],
        ]);

        $response->assertCreated()
            ->assertJsonPath('lessons.0', 'Introduction')
            ->assertJsonPath('lessonDetails.0.title', 'Introduction');

        $this->assertStringContainsString('/storage/courses/intro-course/lessons/', $response->json('lessonDetails.0.image'));
        $this->assertStringContainsString('/storage/courses/intro-course/lessons/', $response->json('lessonDetails.0.video'));
        $this->assertCount(2, Storage::disk('public')->allFiles('courses/intro-course/lessons'));

        $originalImage = $response->json('lessonDetails.0.image');
        $updated = $this->post('/api/courses/intro-course', [
            '_method' => 'PUT',
            'title' => 'Intro Course',
            'author' => 'Course Instructor',
            'lessons' => ['Introduction'],
            'lessonDetails' => [[
                'title' => 'Introduction',
                'videoFile' => UploadedFile::fake()->create('updated.webm', 100, 'video/webm'),
            ]],
        ]);

        $updated->assertOk()
            ->assertJsonPath('lessonDetails.0.image', $originalImage);
        $this->assertStringContainsString('/storage/courses/intro-course/lessons/', $updated->json('lessonDetails.0.video'));
        $this->assertNotSame($response->json('lessonDetails.0.video'), $updated->json('lessonDetails.0.video'));
    }

    public function test_admin_cannot_upload_an_unsupported_lesson_video_type(): void
    {
        $this->withoutMiddleware(RequireFirebaseAdmin::class);
        Storage::fake('public');

        $this->post('/api/courses', [
            'title' => 'Intro Course',
            'author' => 'Course Instructor',
            'lessons' => ['Introduction'],
            'lessonDetails' => [[
                'title' => 'Introduction',
                'videoFile' => UploadedFile::fake()->create('lesson.txt', 10, 'text/plain'),
            ]],
        ])->assertUnprocessable();

        $this->assertDatabaseCount('courses', 0);
    }
}
