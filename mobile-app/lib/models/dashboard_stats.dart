class DashboardStats {
  final int lessonCount;
  final int studentCount;
  final int attendanceCount;
  final int presentCount;
  final int absentCount;
  final double attendanceRate;
  final int todayAttendanceCount;

  DashboardStats({
    required this.lessonCount,
    required this.studentCount,
    required this.attendanceCount,
    required this.presentCount,
    required this.absentCount,
    required this.attendanceRate,
    required this.todayAttendanceCount,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      lessonCount: json['lesson_count'] ?? 0,
      studentCount: json['student_count'] ?? 0,
      attendanceCount: json['attendance_count'] ?? 0,
      presentCount: json['present_count'] ?? 0,
      absentCount: json['absent_count'] ?? 0,
      attendanceRate: (json['attendance_rate'] ?? 0).toDouble(),
      todayAttendanceCount: json['today_attendance_count'] ?? 0,
    );
  }
}