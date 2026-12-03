class Lesson {
  final int id;
  final int teacherId;
  final String lessonCode;
  final String lessonName;
  final String day;
  final String startTime;
  final String endTime;
  final int attendancesCount;
  final int studentsCount;

  Lesson({
    required this.id,
    required this.teacherId,
    required this.lessonCode,
    required this.lessonName,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.attendancesCount,
    required this.studentsCount,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      teacherId: json['teacher_id'],
      lessonCode: json['lesson_code'],
      lessonName: json['lesson_name'],
      day: json['day'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      attendancesCount: json['attendances_count'] ?? 0,
      studentsCount: json['students_count'] ?? 0,
    );
  }
}