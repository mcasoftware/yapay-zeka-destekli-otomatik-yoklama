<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\StudentController;
use App\Http\Controllers\Api\AttendanceController;
use App\Http\Controllers\Api\LessonController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\AuthController;

Route::get('/students', [StudentController::class, 'index']);
Route::post('/students', [StudentController::class, 'store']);
Route::post('/students/{id}/photos', [StudentController::class, 'uploadPhotos']);
Route::get('/students/{id}/photos', [StudentController::class, 'myPhotos']);
Route::delete('/student-photos/{photoId}', [StudentController::class, 'deletePhoto']);
Route::get('/lessons/{id}/attendances', [AttendanceController::class, 'lessonAttendances']);
Route::get('/lessons', [LessonController::class, 'index']);
Route::get('/lessons/{id}', [LessonController::class, 'show']);
Route::get('/lessons/{id}/report', [LessonController::class, 'report']);
Route::get('/dashboard', [DashboardController::class, 'index']);
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/change-password', [AuthController::class, 'changePassword']);
Route::get('/students/{id}/lessons', [StudentController::class, 'myLessons']);
Route::get('/students/{id}/attendances', [StudentController::class, 'myAttendances']);
Route::get('/students/{id}/photos', [StudentController::class, 'myPhotos']);
Route::get('/students/{id}/today-lessons', [StudentController::class, 'todayLessons']);
Route::put('/students/{id}', [StudentController::class, 'update']);
Route::delete('/students/{id}', [StudentController::class, 'destroy']);

Route::post('/attendance/start', [AttendanceController::class, 'start']);
Route::get('/attendance/{id}', [AttendanceController::class, 'show']);
Route::get('/attendances', [AttendanceController::class, 'index']);
