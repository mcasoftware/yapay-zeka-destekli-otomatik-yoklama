class AttendanceStudent {
  final String studentNumber;
  final String firstName;
  final String lastName;
  final String status;
  final String? detectedAt;

  AttendanceStudent({
    required this.studentNumber,
    required this.firstName,
    required this.lastName,
    required this.status,
    this.detectedAt,
  });

  factory AttendanceStudent.fromJson(Map<String, dynamic> json) {
    return AttendanceStudent(
      studentNumber: json['student_number'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      status: json['status'] ?? 'absent',
      detectedAt: json['detected_at'],
    );
  }

  bool get isPresent => status == 'present';
}

class AttendanceResult {
  final int attendanceId;
  final String lesson;
  final String lessonCode;
  final String attendanceDate;
  final String status;
  final int studentCount;
  final List<AttendanceStudent> students;

  AttendanceResult({
    required this.attendanceId,
    required this.lesson,
    required this.lessonCode,
    required this.attendanceDate,
    required this.status,
    required this.studentCount,
    required this.students,
  });

  factory AttendanceResult.fromJson(Map<String, dynamic> json) {
    final List studentList = json['students'] ?? [];

    return AttendanceResult(
      attendanceId: json['attendance_id'],
      lesson: json['lesson'] ?? '',
      lessonCode: json['lesson_code'] ?? '',
      attendanceDate: json['attendance_date'] ?? '',
      status: json['status'] ?? '',
      studentCount: json['student_count'] ?? 0,
      students: studentList
          .map((item) => AttendanceStudent.fromJson(item))
          .toList(),
    );
  }

  int get presentCount => students.where((s) => s.isPresent).length;

  int get absentCount => students.where((s) => !s.isPresent).length;

  double get attendanceRate {
    if (students.isEmpty) return 0;
    return presentCount / students.length;
  }
} 