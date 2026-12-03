<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Lesson;
use App\Models\Student;
use App\Models\Teacher;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'role' => 'required|in:teacher,student',
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|min:6',

            'student_number' => 'required_if:role,student|nullable|unique:students,student_number',
            'department' => 'required_if:role,student|nullable|string',
            'class_name' => 'required_if:role,student|nullable|string',
        ]);

        $user = DB::transaction(function () use ($request) {
            $user = User::create([
                'name' => $request->name,
                'email' => $request->email,
                'password' => Hash::make($request->password),
                'role' => $request->role,
            ]);

            $nameParts = explode(' ', trim($request->name), 2);
            $firstName = $nameParts[0] ?? $request->name;
            $lastName = $nameParts[1] ?? '';

            if ($request->role === 'student') {
                $student = Student::create([
                    'user_id' => $user->id,
                    'student_number' => $request->student_number,
                    'first_name' => $firstName,
                    'last_name' => $lastName,
                    'department' => $request->department,
                    'class_name' => $request->class_name,
                    'email' => $request->email,
                ]);

                $matchingLessons = Lesson::where('department', $student->department)
                    ->where('class_name', $student->class_name)
                    ->pluck('id')
                    ->toArray();

                if (!empty($matchingLessons)) {
                    $student->lessons()->syncWithoutDetaching($matchingLessons);
                }
            }

            if ($request->role === 'teacher') {
                Teacher::create([
                    'user_id' => $user->id,
                    'first_name' => $firstName,
                    'last_name' => $lastName,
                    'email' => $request->email,
                ]);
            }

            return $user;
        });

        $student = $user->role === 'student'
            ? Student::where('user_id', $user->id)->first()
            : null;

        return response()->json([
            'success' => true,
            'message' => 'Kullanıcı başarıyla oluşturuldu.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
                'student_id' => $student?->id,
                'student_number' => $student?->student_number,
            ],
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'login' => 'required',
            'password' => 'required',
        ]);

        $user = null;
        $student = null;

        if (str_contains($request->login, '@')) {
            $user = User::where('email', $request->login)->first();

            if ($user && $user->role === 'student') {
                $student = Student::where('user_id', $user->id)->first();
            }
        } else {
            $student = Student::where('student_number', $request->login)->first();

            if ($student) {
                $user = User::find($student->user_id);
            }
        }

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Kullanıcı bilgileri hatalı.'
            ], 401);
        }

        return response()->json([
            'success' => true,
            'message' => 'Giriş başarılı.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
                'student_id' => $student?->id,
                'student_number' => $student?->student_number,
            ],
        ]);
    }
    public function changePassword(Request $request)
    {
        $request->validate([
            'user_id' => 'required|integer',
            'current_password' => 'required',
            'new_password' => 'required|min:6|confirmed',
        ]);

        $user = User::find($request->user_id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Kullanıcı bulunamadı.'
            ], 404);
        }

        if (!Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Mevcut şifre hatalı.'
            ], 400);
        }

        $user->password = Hash::make($request->new_password);
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Şifre başarıyla değiştirildi.'
        ]);
    }
}