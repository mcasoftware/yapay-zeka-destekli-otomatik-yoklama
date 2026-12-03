class AttendanceSummary {
  final int id;
  final String lesson;
  final String lessonCode;
  final String attendanceDate;
  final String status;
  final int studentCount;
  final String createdAt;

  AttendanceSummary({
    required this.id,
    required this.lesson,
    required this.lessonCode,
    required this.attendanceDate,
    required this.status,
    required this.studentCount,
    required this.createdAt,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      id: json['id'],
      lesson: json['lesson'] ?? '',
      lessonCode: json['lesson_code'] ?? '',
      attendanceDate: json['attendance_date'] ?? '',
      status: json['status'] ?? '',
      studentCount: json['student_count'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
}