<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Course;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Http\UploadedFile;
use RuntimeException;

class CourseController extends Controller
{
    public function index(): JsonResponse
    {
        $courses = Course::with('lessons')->orderBy('id')->get()
            ->map(fn (Course $course): array => $this->courseResponse($course))
            ->all();

        return response()->json($courses);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $this->validatedCourse($request);
        if ($data instanceof JsonResponse) {
            return $data;
        }

        try {
            $course = DB::transaction(function () use ($data): Course {
                $baseSlug = Str::slug($data['title']) ?: 'course';
                $slug = $baseSlug;
                $suffix = 2;

                while (Course::where('slug', $slug)->exists()) {
                    $slug = "{$baseSlug}-{$suffix}";
                    $suffix++;
                }

                $course = Course::create([
                    'slug' => $slug,
                    'title' => $data['title'],
                    'instructor' => $data['author'],
                ]);
                $this->saveLessons($course, $data['lessons'], $data['lessonDetails']);

                return $course->load('lessons');
            });
        } catch (QueryException $exception) {
            $sqlState = $exception->errorInfo[0] ?? null;
            $driverCode = $exception->errorInfo[1] ?? null;
            if ($sqlState === '23505' || ($sqlState === '23000' && (int) $driverCode === 1062)) {
                return response()->json(['error' => 'A course with that name already exists.'], 409);
            }

            throw $exception;
        }

        return response()->json($this->courseResponse($course), 201);
    }

    public function update(Request $request, string $slug): JsonResponse
    {
        $data = $this->validatedCourse($request);
        if ($data instanceof JsonResponse) {
            return $data;
        }

        $course = Course::where('slug', $slug)->first();
        if (!$course) {
            return response()->json(['error' => 'Course not found.'], 404);
        }

        DB::transaction(function () use ($course, $data): void {
            $existingByTitle = $course->lessons()->get()->keyBy('title');

            $course->update([
                'title' => $data['title'],
                'instructor' => $data['author'],
            ]);
            $course->lessons()->delete();
            $this->saveLessons($course, $data['lessons'], $data['lessonDetails'], $existingByTitle->all());
        });

        return response()->json($this->courseResponse($course->load('lessons')));
    }

    public function destroy(string $slug): JsonResponse
    {
        $course = Course::where('slug', $slug)->first();
        if (!$course) {
            return response()->json(['error' => 'Course not found.'], 404);
        }

        $course->delete();

        return response()->json(['deleted' => $slug]);
    }

    private function validatedCourse(Request $request): array|JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'title' => ['required', 'string', 'max:80'],
            'author' => ['required', 'string', 'max:60'],
            'lessons' => ['sometimes', 'array', 'max:100'],
            'lessons.*' => ['string', 'max:160'],
            'lessonDetails' => ['sometimes', 'array', 'max:100'],
            'lessonDetails.*.title' => ['required_with:lessonDetails', 'string', 'max:160'],
            'lessonDetails.*.duration' => ['nullable', 'string', 'max:40'],
            'lessonDetails.*.summary' => ['nullable', 'string', 'max:2000'],
            'lessonDetails.*.keyPoints' => ['nullable', 'array', 'max:10'],
            'lessonDetails.*.keyPoints.*' => ['string', 'max:300'],
            'lessonDetails.*.practice' => ['nullable', 'string', 'max:1000'],
            'lessonDetails.*.example' => ['nullable', 'string', 'max:2000'],
            'lessonDetails.*.sampleData' => ['nullable', 'array'],
            'lessonDetails.*.image' => ['nullable', 'string', 'max:255'],
            'lessonDetails.*.imageAlt' => ['nullable', 'string', 'max:200'],
            'lessonDetails.*.imageFile' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:10240'],
            'lessonDetails.*.videoFile' => ['nullable', 'file', 'mimetypes:video/mp4,video/webm,video/quicktime', 'max:102400'],
            'lessonDetails.*.removeImage' => ['sometimes', 'boolean'],
            'lessonDetails.*.removeVideo' => ['sometimes', 'boolean'],
            'lessonDetails.*.video' => ['nullable', 'string', 'max:255'],
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()->first()], 422);
        }

        $data = $validator->validated();
        $title = trim($data['title']);
        $author = trim($data['author']);
        if ($title === '' || $author === '') {
            return response()->json(['error' => 'Course name and instructor cannot be blank.'], 422);
        }

        $lessons = array_values(array_filter(
            array_map(static fn (string $lesson): string => trim($lesson), $data['lessons'] ?? []),
            static fn (string $lesson): bool => $lesson !== '',
        ));
        if ($lessons === []) {
            $lessons = ['Getting started', 'Core concepts', 'Course project'];
        }

        $lessonDetailsByTitle = [];
        foreach ($data['lessonDetails'] ?? [] as $detail) {
            $detailTitle = trim($detail['title'] ?? '');
            if ($detailTitle !== '') {
                $lessonDetailsByTitle[$detailTitle] = $detail;
            }
        }

        return [
            'title' => $title,
            'author' => $author,
            'lessons' => $lessons,
            'lessonDetails' => $lessonDetailsByTitle,
        ];
    }

    private function saveLessons(Course $course, array $lessons, array $detailsByTitle = [], array $existingByTitle = []): void
    {
        foreach ($lessons as $position => $title) {
            $detail = $detailsByTitle[$title] ?? null;
            $existing = $existingByTitle[$title] ?? null;
            $image = $detail['image'] ?? $existing?->image;
            $video = $detail['video'] ?? $existing?->video;

            if ($detail['removeImage'] ?? false) {
                $image = null;
            }
            if ($detail['removeVideo'] ?? false) {
                $video = null;
            }
            if (($detail['imageFile'] ?? null) instanceof UploadedFile) {
                $image = $this->storeLessonMedia($detail['imageFile'], $course);
            }
            if (($detail['videoFile'] ?? null) instanceof UploadedFile) {
                $video = $this->storeLessonMedia($detail['videoFile'], $course);
            }

            $course->lessons()->create([
                'position' => $position,
                'title' => $title,
                'duration' => $detail['duration'] ?? $existing?->duration,
                'summary' => $detail['summary'] ?? $existing?->summary,
                'key_points' => $detail['keyPoints'] ?? $existing?->key_points,
                'practice' => $detail['practice'] ?? $existing?->practice,
                'example' => $detail['example'] ?? $existing?->example,
                'sample_data' => $detail['sampleData'] ?? $existing?->sample_data,
                'image' => $image,
                'image_alt' => $detail['imageAlt'] ?? $existing?->image_alt,
                'video' => $video,
            ]);
        }
    }

    private function storeLessonMedia(UploadedFile $file, Course $course): string
    {
        $path = $file->storePublicly("courses/{$course->slug}/lessons", 'public');
        if (!is_string($path)) {
            throw new RuntimeException('Unable to store uploaded lesson media.');
        }

        return Storage::disk('public')->url($path);
    }

    private function courseResponse(Course $course): array
    {
        $lessons = $course->lessons->values();

        return [
            'id' => $course->id,
            'slug' => $course->slug,
            'title' => $course->title,
            'author' => $course->instructor,
            'lessons' => $lessons->pluck('title')->all(),
            'lessonDetails' => $lessons->map(static fn ($lesson): array => [
                'title' => $lesson->title,
                'duration' => $lesson->duration,
                'summary' => $lesson->summary,
                'keyPoints' => $lesson->key_points ?? [],
                'practice' => $lesson->practice,
                'example' => $lesson->example,
                'sampleData' => $lesson->sample_data,
                'image' => $lesson->image,
                'imageAlt' => $lesson->image_alt,
                'video' => $lesson->video,
            ])->all(),
        ];
    }
}
