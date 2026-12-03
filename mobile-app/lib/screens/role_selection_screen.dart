import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'student_home_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(Icons.face_retouching_natural,
                  size: 72, color: Colors.indigo),
              const SizedBox(height: 24),
              const Text(
                'YoklamaAI',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Yapay zeka destekli yüz tanıma ile otomatik yoklama sistemi',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const Spacer(),
              _RoleCard(
                title: 'Öğretmen Girişi',
                subtitle: 'Dersler, yoklama alma, raporlar ve geçmiş',
                icon: Icons.school,
                color: Colors.indigo,
                onTap: () => _open(context, const DashboardScreen()),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                title: 'Öğrenci Girişi',
                subtitle: 'Öğrenci kayıt ve yüz fotoğrafı yükleme',
                icon: Icons.person,
                color: Colors.green,
                onTap: () => _open(context, const StudentHomeScreen()),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(color: Colors.grey)),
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