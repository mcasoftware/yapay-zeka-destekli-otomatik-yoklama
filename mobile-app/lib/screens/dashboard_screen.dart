import 'package:flutter/material.dart';

import '../models/dashboard_stats.dart';
import '../services/api_service.dart';
import 'attendance_history_screen.dart';
import 'lessons_screen.dart';
import 'settings_screen.dart';
import 'student_register_screen.dart';
import 'student_management_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardStats> _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  void _loadDashboard() {
    _statsFuture = ApiService().getDashboardStats();
  }

  Future<void> _refreshDashboard() async {
    setState(_loadDashboard);
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ).then((_) => _refreshDashboard());
  }

  String _percentText(double value) {
    return '%${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: FutureBuilder<DashboardStats>(
              future: _statsFuture,
              builder: (context, snapshot) {
                final stats = snapshot.data;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.indigo,
                          child: Icon(
                            Icons.face_retouching_natural,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hoş geldiniz',
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                'YoklamaAI',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openPage(const SettingsScreen()),
                          icon: const Icon(Icons.settings),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.verified_user,
                            color: Colors.white,
                            size: 42,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Yapay Zeka Destekli\nOtomatik Yoklama',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'YOLOv8 Face + Facenet512 ile hızlı ve güvenilir sınıf yoklaması.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        const Text(
                          'Genel Durum',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),

                    if (snapshot.hasError) ...[
                      const SizedBox(height: 12),
                      _ErrorBox(
                        message:
                            'Dashboard verileri alınamadı. Ayarlar bölümünden IP/Port kontrol et.',
                        onRetry: _refreshDashboard,
                      ),
                    ],

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: 'Ders',
                            value: '${stats?.lessonCount ?? '-'}',
                            icon: Icons.class_,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoCard(
                            title: 'Öğrenci',
                            value: '${stats?.studentCount ?? '-'}',
                            icon: Icons.people,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: 'Yoklama',
                            value: '${stats?.attendanceCount ?? '-'}',
                            icon: Icons.fact_check,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoCard(
                            title: 'Bugünkü Yoklama',
                            value: '${stats?.todayAttendanceCount ?? '-'}',
                            icon: Icons.today,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: 'Katılım',
                            value: stats == null
                                ? '-'
                                : _percentText(stats.attendanceRate),
                            icon: Icons.trending_up,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoCard(
                            title: 'Toplam Gelen',
                            value: '${stats?.presentCount ?? '-'}',
                            icon: Icons.person,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: 'Toplam Gelmeyen',
                            value: '${stats?.absentCount ?? '-'}',
                            icon: Icons.person_off,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: _InfoCard(
                            title: 'AI Test',
                            value: '11/11',
                            icon: Icons.check_circle,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Hızlı İşlemler',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _ActionCard(
                      title: 'Derslerim',
                      subtitle:
                          'Dersleri görüntüle ve yoklama işlemlerine devam et.',
                      icon: Icons.menu_book,
                      onTap: () => _openPage(const LessonsScreen()),
                    ),

                    const SizedBox(height: 12),

                    _ActionCard(
                      title: 'Öğrenci Yönetimi',
                      subtitle: 'Öğrenci ekle, düzenle ve sil.',
                      icon: Icons.manage_accounts,
                      onTap: () => _openPage(const StudentManagementScreen()),
                    ),

                    const SizedBox(height: 12),

                    _ActionCard(
                      title: 'Yoklama Geçmişi',
                      subtitle:
                          'Alınan yoklamaları ve öğrenci durumlarını görüntüle.',
                      icon: Icons.history,
                      onTap: () => _openPage(const AttendanceHistoryScreen()),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 126,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.indigo),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.indigo.withValues(alpha: 0.1),
                child: Icon(icon, color: Colors.indigo),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBox({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          TextButton(
            onPressed: onRetry,
            child: const Text('Yenile'),
          ),
        ],
      ),
    );
  }
}