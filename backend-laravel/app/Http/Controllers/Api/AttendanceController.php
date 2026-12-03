<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\AttendanceDetail;
use App\Models\Student;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class AttendanceController extends Controller
{
    public function start(Request $request)
    {
        $request->validate([
            'lesson_id' => 'required|integer',
            'image' => 'required|image|mimes:jpg,jpeg,png|max:10240',
        ]);

        $image = $request->file('image');

        $aiResponse = Http::attach(
            'image',
            file_get_contents($image->getRealPath()),
            $image->getClientOriginalName()
        )->post('http://127.0.0.1:5000/api/v1/yoklama-al');

        if (!$aiResponse->successful()) {
            return response()->json([
                'success' => false,
                'message' => 'AI servisine bağlanırken hata oluştu.',
                'ai_error' => $aiResponse->body()
            ], 500);
        }

        $aiData = $aiResponse->json();

        $attendance = Attendance::create([
            'lesson_id' => $request->lesson_id,
            'attendance_date' => now()->toDateString(),
            'status' => 'completed',
        ]);

        $presentStudentNumbers = $aiData['present_students'] ?? [];

        $lesson = \App\Models\Lesson::with('students')
            ->findOrFail($request->lesson_id);

        $savedDetails = [];

        foreach ($lesson->students as $student) {

            $isPresent = in_array(
                $student->student_number,
                $presentStudentNumbers
            );

            $detail = AttendanceDetail::create([
                'attendance_id' => $attendance->id,
                'student_id' => $student->id,
                'status' => $isPresent ? 'present' : 'absent',
                'detected_at' => $isPresent ? now() : null,
            ]);

            $savedDetails[] = $detail;
        }

        return response()->json([
            'success' => true,
            'message' => 'Yoklama başarıyla alındı.',
            'attendance' => $attendance,
            'detected_face_count' => $aiData['detected_face_count'] ?? 0,
            'present_students' => $presentStudentNumbers,
            'details' => $savedDetails,
            'ai_details' => $aiData['details'] ?? [],
        ], 201);
    }

    public function show($id)
    {
        $attendance = Attendance::with([
            'lesson',
            'details.student'
        ])->find($id);

        if (!$attendance) {
            return response()->json([
                'success' => false,
                'message' => 'Yoklama bulunamadı.'
            ], 404);
        }

        $students = [];

        foreach ($attendance->details as $detail) {
            $students[] = [
                'student_number' => $detail->student->student_number,
                'first_name' => $detail->student->first_name,
                'last_name' => $detail->student->last_name,
                'status' => $detail->status,
                'detected_at' => $detail->detected_at,
            ];
        }

        return response()->json([
            'success' => true,
            'attendance_id' => $attendance->id,
            'lesson' => $attendance->lesson->lesson_name,
            'lesson_code' => $attendance->lesson->lesson_code,
            'attendance_date' => $attendance->attendance_date,
            'status' => $attendance->status,
            'student_count' => count($students),
            'students' => $students,
        ]);
    }
    public function lessonAttendances($id)
    {
        $attendances = Attendance::with('lesson')
            ->where('lesson_id', $id)
            ->orderBy('id', 'desc')
            ->get();

        $data = [];

        foreach ($attendances as $attendance) {
            $data[] = [
                'id' => $attendance->id,
                'lesson' => $attendance->lesson->lesson_name,
                'lesson_code' => $attendance->lesson->lesson_code,
                'attendance_date' => $attendance->attendance_date,
                'status' => $attendance->status,
                'student_count' => $attendance->details()->count(),
                'created_at' => $attendance->created_at,
            ];
        }

        return response()->json([
            'success' => true,
            'lesson_id' => (int) $id,
            'count' => count($data),
            'data' => $data
        ]);
    }
    public function index()
    {
        $attendances = Attendance::with('lesson')
            ->orderBy('id', 'desc')
            ->get();

        $data = [];

        foreach ($attendances as $attendance) {

            $data[] = [
                'id' => $attendance->id,
                'lesson' => $attendance->lesson->lesson_name,
                'lesson_code' => $attendance->lesson->lesson_code,
                'attendance_date' => $attendance->attendance_date,
                'status' => $attendance->status,
                'student_count' => $attendance->details()->count(),
                'created_at' => $attendance->created_at,
            ];
        }

        return response()->json([
            'success' => true,
            'count' => count($data),
            'data' => $data
        ]);
    }
}