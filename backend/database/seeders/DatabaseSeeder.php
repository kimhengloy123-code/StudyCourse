<?php

namespace Database\Seeders;

use App\Models\Course;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $curriculum = json_decode(
            file_get_contents(__DIR__.'/course_lessons.json'),
            true,
            512,
            JSON_THROW_ON_ERROR,
        );

        $previousLessons = [
            'data-science' => ['Introduction to data science', 'Working with datasets', 'Building predictive models', 'Presenting insights'],
            'data-analysis' => ['Introduction to analysis', 'Cleaning your data', 'Finding useful patterns', 'Sharing your results'],
            'java-programming' => ['Java fundamentals', 'Classes and objects', 'Collections and exceptions', 'Building a Java application'],
            'data-engineering' => ['Data pipeline fundamentals', 'Working with databases', 'Building reliable workflows', 'Monitoring your pipeline'],
            'cc-programming' => ['Your first program', 'Variables and control flow', 'Functions and data structures', 'Building a small project'],
            'python-programming' => ['Python fundamentals', 'Working with collections', 'Functions and modules', 'Building a small project'],
            'htmlcss-programming' => ['Building your first page', 'Structuring content with HTML', 'Styling with CSS', 'Making a responsive layout'],
            'javascript-programming' => ['JavaScript fundamentals', 'Working with the DOM', 'Events and interaction', 'Building a small project'],
            'cybersecurity-fundamentals' => ['Introduction to cybersecurity', 'Threats and vulnerabilities', 'Network security', 'Security best practices', 'Mini security project'],
        ];

        $javaDetails = $curriculum['java-programming']['lessons'] ?? [];
        $legacyCourse = Course::where('slug', 'data-visualization')->first();
        if ($legacyCourse && !Course::where('slug', 'java-programming')->exists()) {
            $legacyCourse->update([
                'slug' => 'java-programming',
                'title' => 'Java Programming',
            ]);
            $legacyCourse->lessons()->delete();
            $this->createLessons($legacyCourse, $javaDetails);
        }

        foreach ($curriculum as $slug => $entry) {
            $title = $entry['title'];
            $lessonDetails = $entry['lessons'];
            $course = Course::firstOrCreate(
                ['slug' => Str::slug($title) ?: $slug],
                ['title' => $title, 'instructor' => 'Norn Kimheng'],
            );

            $existingLessons = $course->lessons()->get();
            $existingTitles = $existingLessons->pluck('title')->all();
            $targetTitles = array_column($lessonDetails, 'title');

            if ($existingTitles === [] || $existingTitles === ($previousLessons[$course->slug] ?? null)) {
                if ($existingTitles !== $targetTitles) {
                    $course->lessons()->delete();
                    $this->createLessons($course, $lessonDetails);
                    continue;
                }
            }

            // Backfill or refresh built-in beginner lesson details, sample data, and images.
            $detailsByTitle = [];
            foreach ($lessonDetails as $detail) {
                $detailsByTitle[$detail['title']] = $detail;
            }

            foreach ($existingLessons as $lesson) {
                $detail = $detailsByTitle[$lesson->title] ?? null;
                if (!$detail) {
                    continue;
                }

                $needsBackfill = $lesson->summary === null
                    || $lesson->sample_data === null
                    || $lesson->image === null;

                if (!$needsBackfill) {
                    continue;
                }

                $lesson->update([
                    'duration' => $detail['duration'] ?? $lesson->duration,
                    'summary' => $detail['summary'] ?? $lesson->summary,
                    'key_points' => $detail['keyPoints'] ?? $lesson->key_points,
                    'practice' => $detail['practice'] ?? $lesson->practice,
                    'example' => $detail['example'] ?? $lesson->example,
                    'sample_data' => $detail['sampleData'] ?? $lesson->sample_data,
                    'image' => $detail['image'] ?? $lesson->image,
                    'image_alt' => $detail['imageAlt'] ?? $lesson->image_alt,
                ]);
            }
        }
    }

    /**
     * @param  array<int, array<string, mixed>>  $lessonDetails
     */
    private function createLessons(Course $course, array $lessonDetails): void
    {
        foreach ($lessonDetails as $position => $detail) {
            $course->lessons()->create([
                'position' => $position,
                'title' => $detail['title'],
                'duration' => $detail['duration'] ?? null,
                'summary' => $detail['summary'] ?? null,
                'key_points' => $detail['keyPoints'] ?? null,
                'practice' => $detail['practice'] ?? null,
                'example' => $detail['example'] ?? null,
                'sample_data' => $detail['sampleData'] ?? null,
                'image' => $detail['image'] ?? null,
                'image_alt' => $detail['imageAlt'] ?? null,
            ]);
        }
    }
}
