<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\CourseRegistrationConfirmation;
use App\Models\Course;
use App\Models\CourseRegistration;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Validator;
use InvalidArgumentException;
use Symfony\Component\Mailer\Exception\TransportExceptionInterface;

class RegistrationController extends Controller
{
    public const CSV_RELATIVE_PATH = 'app/student_registrations.csv';

    public function index(): JsonResponse
    {
        $registrations = CourseRegistration::with('course')
            ->latest()
            ->get()
            ->map(static fn (CourseRegistration $registration): array => [
                'id' => $registration->id,
                'name' => $registration->learner_name,
                'email' => $registration->email,
                'course' => [
                    'slug' => $registration->course?->slug,
                    'title' => $registration->course?->title,
                ],
                'registeredAt' => $registration->created_at?->toIso8601String(),
            ])
            ->all();

        return response()->json($registrations);
    }

    public function export(): Response
    {
        $csv = $this->buildCsvContent();
        $this->writeCsvFile($csv);

        return response($csv, 200, [
            'Content-Type' => 'text/csv; charset=UTF-8',
            'Content-Disposition' => 'attachment; filename="student_registrations.csv"',
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'name' => ['required', 'string', 'min:1', 'max:80'],
            'email' => ['required', 'email', 'max:254'],
            'courseSlug' => ['required', 'string', 'regex:/^[a-z0-9-]{1,100}$/'],
        ]);

        if ($validator->fails()) {
            return response()->json(['error' => $validator->errors()->first()], 422);
        }

        $data = $validator->validated();
        $name = trim($data['name']);
        $email = strtolower(trim($data['email']));
        if ($name === '') {
            return response()->json(['error' => 'Name cannot be blank.'], 422);
        }

        $course = Course::where('slug', $data['courseSlug'])->first();
        if (!$course) {
            return response()->json([
                'error' => 'That course is no longer available. Choose another course.',
            ], 404);
        }

        try {
            $registration = CourseRegistration::create([
                'learner_name' => $name,
                'email' => $email,
                'course_id' => $course->id,
            ]);
        } catch (QueryException $exception) {
            $sqlState = $exception->errorInfo[0] ?? null;
            $driverCode = $exception->errorInfo[1] ?? null;
            if ($sqlState === '23505' || ($sqlState === '23000' && (int) $driverCode === 1062)) {
                return response()->json([
                    'error' => 'This email is already registered for that course.',
                ], 409);
            }

            throw $exception;
        }

        $this->syncCsvFile();

        $emailSent = false;
        if (in_array(config('mail.default'), ['log', 'array'], true)) {
            $emailMessage = 'Registration saved. Email delivery is not configured yet.';
        } else {
            try {
                Mail::to($registration->email)->send(
                    new CourseRegistrationConfirmation($registration->learner_name, $course),
                );
                $emailSent = true;
                $emailMessage = "Confirmation email sent to {$registration->email}.";
            } catch (TransportExceptionInterface | InvalidArgumentException $exception) {
                Log::warning('Course registration saved but its confirmation email could not be sent.', [
                    'registration_id' => $registration->id,
                    'exception' => $exception,
                ]);
                $emailMessage = 'Registration saved, but we could not send the confirmation email.';
            }
        }

        return response()->json([
            'id' => $registration->id,
            'name' => $registration->learner_name,
            'email' => $registration->email,
            'emailSent' => $emailSent,
            'emailMessage' => $emailMessage,
            'course' => [
                'slug' => $course->slug,
                'title' => $course->title,
            ],
        ], 201);
    }

    private function syncCsvFile(): void
    {
        try {
            $this->writeCsvFile($this->buildCsvContent());
        } catch (\Throwable $exception) {
            Log::warning('Unable to update student_registrations.csv.', [
                'exception' => $exception,
            ]);
        }
    }

    private function buildCsvContent(): string
    {
        $handle = fopen('php://temp', 'r+');
        fputcsv($handle, ['id', 'student_name', 'email', 'course_slug', 'course_title', 'registered_at']);

        $registrations = CourseRegistration::with('course')->latest()->get();
        foreach ($registrations as $registration) {
            fputcsv($handle, [
                $registration->id,
                $registration->learner_name,
                $registration->email,
                $registration->course?->slug ?? '',
                $registration->course?->title ?? '',
                $registration->created_at?->toIso8601String() ?? '',
            ]);
        }

        rewind($handle);
        $csv = stream_get_contents($handle) ?: '';
        fclose($handle);

        return $csv;
    }

    private function writeCsvFile(string $csv): void
    {
        $path = storage_path(self::CSV_RELATIVE_PATH);
        $directory = dirname($path);
        if (!is_dir($directory)) {
            mkdir($directory, 0775, true);
        }
        file_put_contents($path, $csv, LOCK_EX);
    }
}
