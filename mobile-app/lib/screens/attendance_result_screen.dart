import 'package:flutter/material.dart';

import '../models/attendance_result.dart';

class AttendanceResultScreen extends StatelessWidget {
  final AttendanceResult result;

  const AttendanceResultScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final rate = (result.attendanceRate * 100).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoklama Sonucu'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${result.lessonCode} - ${result.lesson}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Tarih: ${result.attendanceDate}'),
                  Text('Yoklama ID: ${result.attendanceId}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Toplam',
                  value: '${result.studentCount}',
                  icon: Icons.groups,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Mevcut',
                  value: '${result.presentCount}',
                  icon: Icons.check_circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Yok',
                  value: '${result.absentCount}',
                  icon: Icons.cancel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.percent),
              ),
              title: const Text('Katılım Oranı'),
              subtitle: Text(
                '%$rate',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Öğrenci Listesi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...result.students.map((student) {
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      student.isPresent ? Colors.green : Colors.red,
                  child: Icon(
                    student.isPresent ? Icons.check : Icons.close,
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  '${student.firstName} ${student.lastName}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(student.studentNumber),
                trailing: Text(
                  student.isPresent ? 'Geldi' : 'Gelmedi',
                  style: TextStyle(
                    color: student.isPresent ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}