import 'package:flutter/material.dart';

import '../models/attendance_summary.dart';
import '../services/api_service.dart';
import 'attendance_result_screen.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late Future<List<AttendanceSummary>> _attendancesFuture;

  @override
  void initState() {
    super.initState();
    _attendancesFuture = ApiService().getAttendances();
  }

  Future<void> _refresh() async {
    setState(() {
      _attendancesFuture = ApiService().getAttendances();
    });
  }

  Future<void> _openDetail(AttendanceSummary attendance) async {
    try {
      final result = await ApiService().getAttendanceResult(attendance.id);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AttendanceResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Yoklama detayı alınamadı: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _statusText(String status) {
    if (status == 'completed') return 'Tamamlandı';
    if (status == 'active') return 'Aktif';
    return status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yoklama Geçmişi'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<AttendanceSummary>>(
          future: _attendancesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 80),
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Yoklamalar alınamadı.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar Dene'),
                  ),
                ],
              );
            }

            final attendances = snapshot.data ?? [];

            if (attendances.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  SizedBox(height: 120),
                  Icon(Icons.fact_check_outlined, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'Henüz yoklama bulunamadı.',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: attendances.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final attendance = attendances[index];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.fact_check),
                    ),
                    title: Text(
                      '${attendance.lessonCode} - ${attendance.lesson}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Tarih: ${attendance.attendanceDate}\n'
                      'Öğrenci sayısı: ${attendance.studentCount} | ${_statusText(attendance.status)}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDetail(attendance),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}