import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';

class StudentLessonsScreen extends StatefulWidget {
  final AppUser user;

  const StudentLessonsScreen({
    super.key,
    required this.user,
  });

  @override
  State<StudentLessonsScreen> createState() => _StudentLessonsScreenState();
}

class _StudentLessonsScreenState extends State<StudentLessonsScreen> {
  late Future<List<dynamic>> _lessonsFuture;

  @override
  void initState() {
    super.initState();

    final studentId = widget.user.studentId;

    if (studentId == null) {
      _lessonsFuture = Future.error('Öğrenci ID bulunamadı.');
    } else {
      _lessonsFuture = ApiService().getStudentLessons(studentId);
    }
  }

  String _dayToTurkish(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return 'Pazartesi';
      case 'tuesday':
        return 'Salı';
      case 'wednesday':
        return 'Çarşamba';
      case 'thursday':
        return 'Perşembe';
      case 'friday':
        return 'Cuma';
      case 'saturday':
        return 'Cumartesi';
      case 'sunday':
        return 'Pazar';
      default:
        return day;
    }
  }

  String _shortTime(dynamic value) {
    final text = value?.toString() ?? '';
    if (text.length >= 5) {
      return text.substring(0, 5);
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Derslerim'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _lessonsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Hata: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final lessons = snapshot.data ?? [];

          if (lessons.isEmpty) {
            return const Center(
              child: Text('Kayıtlı ders bulunamadı.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lessons.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final lesson = lessons[index];

              final lessonCode = lesson['lesson_code'] ?? '';
              final lessonName = lesson['lesson_name'] ?? '';
              final day = _dayToTurkish(lesson['day'] ?? '');
              final startTime = _shortTime(lesson['start_time']);
              final endTime = _shortTime(lesson['end_time']);

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.green.withOpacity(0.12),
                      child: const Icon(
                        Icons.menu_book,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$lessonCode - $lessonName',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('$day | $startTime - $endTime'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}