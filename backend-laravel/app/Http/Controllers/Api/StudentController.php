<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Student;
use App\Models\StudentPhoto;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use App\Models\Lesson;
use Illuminate\Support\Facades\Storage;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class StudentController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'data' => Student::all()
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'student_number' => 'required|unique:students,student_number',
            'first_name' => 'required',
            'last_name' => 'required',
            'department' => 'required',
            'class_name' => 'required',
            'email' => 'nullable|email',
        ]);

        $student = DB::transaction(function () use ($validated) {
            $studentNumber = $validated['student_number'];

            $user = User::create([
                'name' => $validated['first_name'] . ' ' . $validated['last_name'],
                'email' => $studentNumber . '@student.local',
                'password' => Hash::make($studentNumber),
                'role' => 'student',
            ]);

            $student = Student::create([
                'user_id' => $user->id,
                'student_number' => $validated['student_number'],
                'first_name' => $validated['first_name'],
                'last_name' => $validated['last_name'],
                'department' => $validated['department'],
                'class_name' => $validated['class_name'],
                'email' => $validated['email'] ?? null,
            ]);

            $matchingLessons = Lesson::where('department', $student->department)
                ->where('class_name', $student->class_name)
                ->pluck('id')
                ->toArray();

            if (!empty($matchingLessons)) {
                $student->lessons()->syncWithoutDetaching($matchingLessons);
            }

            return $student;
        });

        return response()->json([
            'success' => true,
            'message' => 'Öğrenci başarıyla eklendi. Giriş şifresi okul numarasıdır.',
            'data' => $student
        ], 201);
    }

    public function uploadPhotos(Request $request, $id)
    {
        $student = Student::find($id);

        if (!$student) {
            return response()->json([
                'success' => false,
                'message' => 'Öğrenci bulunamadı.'
            ], 404);
        }

        $request->validate([
            'photos' => 'required|array|min:1|max:5',
            'photos.*' => 'required|image|mimes:jpg,jpeg,png|max:5120',
        ]);

        $savedPhotos = [];

        foreach ($request->file('photos') as $photo) {
            $path = $photo->store(
                'students/' . $student->student_number,
                'public'
            );

            $studentPhoto = StudentPhoto::create([
                'student_id' => $student->id,
                'photo_path' => $path,
                'embedding' => null,
            ]);

            $savedPhotos[] = $studentPhoto;

            try {

                Http::attach(
                    'image',
                    file_get_contents($photo->getRealPath()),
                    $photo->getClientOriginalName()
                )->post(
                    'http://127.0.0.1:5000/api/v1/student-embedding',
                    [
                        'student_number' => $student->student_number
                    ]
                );

            } catch (\Exception $e) {

                \Log::error(
                    'AI Embedding Error: ' . $e->getMessage()
                );

            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Fotoğraflar başarıyla yüklendi.',
            'data' => $savedPhotos
        ], 201);
    }
    public function myLessons($id)
    {
        $student = Student::with('lessons')->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $student->lessons
        ]);
    }

    public function myAttendances($id)
    {
        $student = Student::with([
            'attendanceDetails.attendance.lesson'
        ])->findOrFail($id);

        $data = $student->attendanceDetails->map(function ($detail) {
            return [
                'lesson_name' => $detail->attendance->lesson->lesson_name,
                'lesson_code' => $detail->attendance->lesson->lesson_code,
                'attendance_date' => $detail->attendance->attendance_date,
                'status' => $detail->status,
                'detected_at' => $detail->detected_at,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $data
        ]);
    }

    public function myPhotos($id)
    {
        $student = Student::with('photos')->find($id);

        if (!$student) {
            return response()->json([
                'success' => false,
                'message' => 'Öğrenci bulunamadı.'
            ], 404);
        }

        $photos = $student->photos->map(function ($photo) {
            return [
                'id' => $photo->id,
                'student_id' => $photo->student_id,
                'photo_path' => $photo->photo_path,
                'photo_url' => asset('storage/' . $photo->photo_path),
                'created_at' => $photo->created_at,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $photos
        ]);
    }
    public function todayLessons($id)
    {
        $student = Student::with('lessons')->findOrFail($id);

        $today = now()->format('l');
        $todayDate = now()->toDateString();

        $lessons = $student->lessons()
            ->where('day', $today)
            ->get();

        $data = $lessons->map(function ($lesson) use ($student, $todayDate) {
            $detail = \App\Models\AttendanceDetail::where('student_id', $student->id)
                ->whereHas('attendance', function ($query) use ($lesson, $todayDate) {
                    $query->where('lesson_id', $lesson->id)
                        ->where('attendance_date', $todayDate);
                })
                ->first();

            return [
                'lesson_id' => $lesson->id,
                'lesson_code' => $lesson->lesson_code,
                'lesson_name' => $lesson->lesson_name,
                'day' => $lesson->day,
                'start_time' => $lesson->start_time,
                'end_time' => $lesson->end_time,
                'attendance_taken' => $detail !== null,
                'status' => $detail?->status,
            ];
        });

        return response()->json([
            'success' => true,
            'date' => $todayDate,
            'day' => $today,
            'data' => $data,
        ]);
    }
    public function update(Request $request, $id)
    {
        $student = Student::findOrFail($id);

        $validated = $request->validate([
            'student_number' => 'required|unique:students,student_number,' . $student->id,
            'first_name' => 'required',
            'last_name' => 'required',
            'department' => 'required',
            'class_name' => 'required',
            'email' => 'nullable|email',
        ]);

        $student->update($validated);

        if ($student->user_id) {
            $student->user->update([
                'name' => $student->first_name . ' ' . $student->last_name,
                'email' => $student->email ?? $student->student_number . '@student.local',
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Öğrenci başarıyla güncellendi.',
            'data' => $student
        ]);
    }

    public function destroy($id)
    {
        $student = Student::findOrFail($id);
        $userId = $student->user_id;

        $student->photos()->delete();
        $student->lessons()->detach();
        $student->attendanceDetails()->delete();
        $student->delete();

        if ($userId) {
            \App\Models\User::where('id', $userId)->delete();
        }

        return response()->json([
            'success' => true,
            'message' => 'Öğrenci başarıyla silindi.'
        ]);
    }
    public function deletePhoto($photoId)
    {
        $photo = StudentPhoto::with('student')->find($photoId);

        if (!$photo) {
            return response()->json([
                'success' => false,
                'message' => 'Fotoğraf bulunamadı.'
            ], 404);
        }

        $student = $photo->student;
        $studentNumber = $student->student_number;

        if (Storage::disk('public')->exists($photo->photo_path)) {
            Storage::disk('public')->delete($photo->photo_path);
        }

        $photo->delete();

        try {
            Http::delete(
                'http://127.0.0.1:5000/api/v1/student-embeddings/' . $studentNumber
            );

            $remainingPhotos = StudentPhoto::where('student_id', $student->id)->get();

            foreach ($remainingPhotos as $remainingPhoto) {
                $fullPath = storage_path('app/public/' . $remainingPhoto->photo_path);

                if (!file_exists($fullPath)) {
                    continue;
                }

                Http::attach(
                    'image',
                    file_get_contents($fullPath),
                    basename($fullPath)
                )->post(
                    'http://127.0.0.1:5000/api/v1/student-embedding',
                    [
                        'student_number' => $studentNumber
                    ]
                );
            }
        } catch (\Exception $e) {
            \Log::error('AI Embedding Delete/Rebuild Error: ' . $e->getMessage());
        }

        return response()->json([
            'success' => true,
            'message' => 'Fotoğraf silindi ve AI embedding kayıtları güncellendi.'
        ]);
    }
}