class LessonReportStudent {
  final int studentId;
  final String studentNumber;
  final String firstName;
  final String lastName;
  final int presentCount;
  final int totalAttendances;
  final double attendanceRate;

  LessonReportStudent({
    required this.studentId,
    required this.studentNumber,
    required this.firstName,
    required this.lastName,
    required this.presentCount,
    required this.totalAttendances,
    required this.attendanceRate,
  });

  factory LessonReportStudent.fromJson(Map<String, dynamic> json) {
    return LessonReportStudent(
      studentId: json['student_id'],
      studentNumber: json['student_number'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      presentCount: json['present_count'] ?? 0,
      totalAttendances: json['total_attendances'] ?? 0,
      attendanceRate: (json['attendance_rate'] ?? 0).toDouble(),
    );
  }
}

class LessonReport {
  final int lessonId;
  final String lessonCode;
  final String lessonName;
  final int totalAttendances;
  final int studentCount;
  final List<LessonReportStudent> students;

  LessonReport({
    required this.lessonId,
    required this.lessonCode,
    required this.lessonName,
    required this.totalAttendances,
    required this.studentCount,
    required this.students,
  });

  factory LessonReport.fromJson(Map<String, dynamic> json) {
    final List data = json['data'] ?? [];

    return LessonReport(
      lessonId: json['lesson_id'],
      lessonCode: json['lesson_code'] ?? '',
      lessonName: json['lesson_name'] ?? '',
      totalAttendances: json['total_attendances'] ?? 0,
      studentCount: json['student_count'] ?? 0,
      students: data.map((item) => LessonReportStudent.fromJson(item)).toList(),
    );
  }

  double get averageRate {
    if (students.isEmpty) return 0;
    final total = students.fold<double>(
      0,
      (sum, student) => sum + student.attendanceRate,
    );
    return total / students.length;
  }
}