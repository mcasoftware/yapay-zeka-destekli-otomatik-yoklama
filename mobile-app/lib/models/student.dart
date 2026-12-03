class Student {
  final int id;
  final String studentNumber;
  final String firstName;
  final String lastName;
  final String department;
  final String className;
  final String? email;

  Student({
    required this.id,
    required this.studentNumber,
    required this.firstName,
    required this.lastName,
    required this.department,
    required this.className,
    this.email,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      studentNumber: json['student_number'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      department: json['department'] ?? '',
      className: json['class_name'] ?? '',
      email: json['email'],
    );
  }
}