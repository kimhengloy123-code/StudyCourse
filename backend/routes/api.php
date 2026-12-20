<?php

use App\Http\Controllers\Api\AdminSessionController;
use App\Http\Controllers\Api\CourseController;
use App\Http\Controllers\Api\RegistrationController;
use App\Http\Middleware\RequireFirebaseAdmin;
use Illuminate\Support\Facades\Route;

Route::get('/courses', [CourseController::class, 'index']);
Route::post('/registrations', [RegistrationController::class, 'store']);

Route::post('/admin/login', [AdminSessionController::class, 'login']);
Route::get('/admin/session', [AdminSessionController::class, 'show']);
Route::post('/admin/logout', [AdminSessionController::class, 'logout']);

Route::middleware(RequireFirebaseAdmin::class)->group(function (): void {
    Route::get('/admin/registrations', [RegistrationController::class, 'index']);
    Route::get('/admin/registrations/export', [RegistrationController::class, 'export']);
    Route::post('/courses', [CourseController::class, 'store']);
    Route::put('/courses/{slug}', [CourseController::class, 'update'])
        ->where('slug', '[a-z0-9-]+');
    Route::delete('/courses/{slug}', [CourseController::class, 'destroy'])
        ->where('slug', '[a-z0-9-]+');
});
