import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';

class StudentTodayLessonsScreen extends StatefulWidget {
  final AppUser user;

  const StudentTodayLessonsScreen({
    super.key,
    required this.user,
  });

  @override
  State<StudentTodayLessonsScreen> createState() =>
      _StudentTodayLessonsScreenState();
}

class _StudentTodayLessonsScreenState extends State<StudentTodayLessonsScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();

    final studentId = widget.user.studentId;

    if (studentId == null) {
      _future = Future.error('Öğrenci ID bulunamadı.');
    } else {
      _future = ApiService().getStudentTodayLessons(studentId);
    }
  }

  String _shortTime(dynamic value) {
    final text = value?.toString() ?? '';
    if (text.length >= 5) return text.substring(0, 5);
    return text;
  }

  String _statusText(dynamic item) {
    if (item['attendance_taken'] != true) {
      return 'Yoklama alınmadı';
    }

    return item['status'] == 'present'
        ? 'Katıldın'
        : 'Katılmadın';
  }

  Color _statusColor(dynamic item) {
    if (item['attendance_taken'] != true) {
      return Colors.orange;
    }

    return item['status'] == 'present'
        ? Colors.green
        : Colors.red;
  }

  IconData _statusIcon(dynamic item) {
    if (item['attendance_taken'] != true) {
      return Icons.schedule;
    }

    return item['status'] == 'present'
        ? Icons.check
        : Icons.close;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bugünkü Dersler'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Hata: ${snapshot.error}'),
            );
          }

          final lessons = snapshot.data ?? [];

          if (lessons.isEmpty) {
            return const Center(
              child: Text('Bugün kayıtlı dersin bulunmuyor.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lessons.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final lesson = lessons[index];

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          _statusColor(lesson).withOpacity(0.12),
                      child: Icon(
                        _statusIcon(lesson),
                        color: _statusColor(lesson),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${lesson['lesson_code']} - ${lesson['lesson_name']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_shortTime(lesson['start_time'])} - ${_shortTime(lesson['end_time'])}',
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _statusText(lesson),
                      style: TextStyle(
                        color: _statusColor(lesson),
                        fontWeight: FontWeight.bold,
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