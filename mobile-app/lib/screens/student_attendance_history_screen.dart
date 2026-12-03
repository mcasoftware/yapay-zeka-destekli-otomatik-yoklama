import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';

class StudentAttendanceHistoryScreen extends StatefulWidget {
  final AppUser user;

  const StudentAttendanceHistoryScreen({
    super.key,
    required this.user,
  });

  @override
  State<StudentAttendanceHistoryScreen> createState() =>
      _StudentAttendanceHistoryScreenState();
}

class _StudentAttendanceHistoryScreenState
    extends State<StudentAttendanceHistoryScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();

    final studentId = widget.user.studentId;

    if (studentId == null) {
      _future = Future.error('Öğrenci ID bulunamadı.');
    } else {
      _future = ApiService().getStudentAttendances(studentId);
    }
  }

  Color _statusColor(String status) {
    return status == 'present' ? Colors.green : Colors.red;
  }

  String _statusText(String status) {
    return status == 'present' ? 'Katıldı' : 'Katılmadı';
  }

  String _formatDate(String value) {
    final parts = value.split('-');
    if (parts.length == 3) {
      return '${parts[2]}.${parts[1]}.${parts[0]}';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoklama Geçmişim'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text('Yoklama kaydı bulunamadı.'));
          }

          final total = data.length;
          final present = data.where((e) => e['status'] == 'present').length;
          final absent = total - present;
          final rate = total == 0 ? 0 : ((present / total) * 100).round();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _StatBox(
                    title: 'Toplam',
                    value: total.toString(),
                    icon: Icons.list_alt,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    title: 'Katıldı',
                    value: present.toString(),
                    icon: Icons.check_circle,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _StatBox(
                    title: 'Katılmadı',
                    value: absent.toString(),
                    icon: Icons.cancel,
                  ),
                  const SizedBox(width: 10),
                  _StatBox(
                    title: 'Oran',
                    value: '%$rate',
                    icon: Icons.percent,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Yoklama Kayıtları',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...data.map((item) {
                final status = item['status'] ?? 'absent';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _statusColor(status).withOpacity(0.12),
                        child: Icon(
                          status == 'present' ? Icons.check : Icons.close,
                          color: _statusColor(status),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['lesson_name'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(_formatDate(item['attendance_date'] ?? '')),
                          ],
                        ),
                      ),
                      Text(
                        _statusText(status),
                        style: TextStyle(
                          color: _statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatBox({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}