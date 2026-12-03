<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Lesson;

class LessonController extends Controller
{
    public function index()
    {
        $lessons = Lesson::withCount('attendances')
            ->orderBy('id', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'count' => $lessons->count(),
            'data' => $lessons
        ]);
    }

    public function show($id)
    {
        $lesson = Lesson::withCount([
            'attendances',
            'students'
        ])->find($id);

        if (!$lesson) {
            return response()->json([
                'success' => false,
                'message' => 'Ders bulunamadı.'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $lesson
        ]);
    }

    public function report($id)
    {
        $lesson = Lesson::with([
            'students',
            'attendances.details'
        ])->find($id);

        if (!$lesson) {
            return response()->json([
                'success' => false,
                'message' => 'Ders bulunamadı.'
            ], 404);
        }

        $totalAttendances = $lesson->attendances->count();

        $report = [];

        foreach ($lesson->students as $student) {

            $presentCount = 0;

            foreach ($lesson->attendances as $attendance) {

                $detail = $attendance->details
                    ->where('student_id', $student->id)
                    ->first();

                if ($detail && $detail->status === 'present') {
                    $presentCount++;
                }
            }

            $attendanceRate = $totalAttendances > 0
                ? round(($presentCount / $totalAttendances) * 100, 2)
                : 0;

            $report[] = [
                'student_id' => $student->id,
                'student_number' => $student->student_number,
                'first_name' => $student->first_name,
                'last_name' => $student->last_name,
                'present_count' => $presentCount,
                'total_attendances' => $totalAttendances,
                'attendance_rate' => $attendanceRate,
            ];
        }

        usort($report, function ($a, $b) {
            return $b['attendance_rate'] <=> $a['attendance_rate'];
        });

        return response()->json([
            'success' => true,
            'lesson_id' => $lesson->id,
            'lesson_code' => $lesson->lesson_code,
            'lesson_name' => $lesson->lesson_name,
            'total_attendances' => $totalAttendances,
            'student_count' => count($report),
            'data' => $report
        ]);
    }
}