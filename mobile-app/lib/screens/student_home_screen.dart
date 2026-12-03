import 'package:flutter/material.dart';

import '../models/app_user.dart';
import 'settings_screen.dart';
import 'student_lessons_screen.dart';
import 'student_attendance_history_screen.dart';
import 'student_today_lessons_screen.dart';
import 'student_face_info_screen.dart';
import 'change_password_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  final AppUser user;

  const StudentHomeScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Paneli'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.school, color: Colors.white, size: 44),
                const SizedBox(height: 16),
                Text(
                  'Hoş Geldin ${user.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.studentNumber == null
                      ? 'Derslerini ve yoklama bilgilerini görüntüleyebilirsin.'
                      : 'Öğrenci No: ${user.studentNumber}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _MenuCard(
            icon: Icons.menu_book,
            title: 'Derslerim',
            subtitle: 'Kayıtlı olduğun dersleri görüntüle',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentLessonsScreen(user: user),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          _MenuCard(
            icon: Icons.fact_check,
            title: 'Yoklama Geçmişim',
            subtitle: 'Katıldığın yoklamaları incele',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StudentAttendanceHistoryScreen(
                    user: user,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          _MenuCard(
            icon: Icons.calendar_today,
            title: 'Bugünkü Dersler',
            subtitle: 'Bugünkü yoklama durumlarını görüntüle',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentTodayLessonsScreen(user: user),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          _MenuCard(
            icon: Icons.face,
            title: 'Yüz Bilgilerim',
            subtitle: 'Kayıtlı yüz fotoğraflarını yönet',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentFaceInfoScreen(user: user),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          _MenuCard(
            icon: Icons.lock_reset,
            title: 'Şifre Değiştir',
            subtitle: 'Hesap şifreni güncelle',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangePasswordScreen(user: user),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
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
                backgroundColor: Colors.green.withOpacity(0.12),
                child: Icon(icon, color: Colors.green),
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