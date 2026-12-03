<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\AttendanceDetail;
use App\Models\Lesson;
use App\Models\Student;

class DashboardController extends Controller
{
    public function index()
    {
        $lessonCount = Lesson::count();

        $studentCount = Student::count();

        $attendanceCount = Attendance::count();

        $presentCount = AttendanceDetail::where(
            'status',
            'present'
        )->count();

        $absentCount = AttendanceDetail::where(
            'status',
            'absent'
        )->count();

        $totalDetails = $presentCount + $absentCount;

        $attendanceRate = $totalDetails > 0
            ? round(($presentCount / $totalDetails) * 100, 2)
            : 0;

        $todayAttendanceCount = Attendance::whereDate(
            'attendance_date',
            now()->toDateString()
        )->count();

        return response()->json([
            'success' => true,
            'data' => [
                'lesson_count' => $lessonCount,
                'student_count' => $studentCount,
                'attendance_count' => $attendanceCount,

                'present_count' => $presentCount,
                'absent_count' => $absentCount,

                'attendance_rate' => $attendanceRate,

                'today_attendance_count' => $todayAttendanceCount,
            ]
        ]);
    }
}