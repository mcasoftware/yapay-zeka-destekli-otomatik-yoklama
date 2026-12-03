class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? studentId;
  final String? studentNumber;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.studentId,
    this.studentNumber,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      studentId: json['student_id'],
      studentNumber: json['student_number'],
    );
  }
}