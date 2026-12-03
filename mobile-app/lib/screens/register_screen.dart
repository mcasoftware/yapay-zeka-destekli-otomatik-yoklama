import 'package:flutter/material.dart';


import '../services/api_service.dart';
import 'dashboard_screen.dart';
import 'student_home_screen.dart';
import '../models/app_user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String _role = 'student';

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentNumberController = TextEditingController();
  final _departmentController =
      TextEditingController(text: 'Bilgisayar Muhendisligi');
  final _classNameController = TextEditingController(text: '4');

  bool _loading = false;

  Future<void> _register() async {
    try {
      setState(() => _loading = true);

      final user = await ApiService().register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        role: _role,
        studentNumber: _studentNumberController.text.trim(),
        department: _departmentController.text.trim(),
        className: _classNameController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => user.role == 'teacher'
              ? const DashboardScreen()
              : StudentHomeScreen(user: user),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = _role == 'student';

    return Scaffold(
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'student',
                label: Text('Öğrenci'),
                icon: Icon(Icons.person),
              ),
              ButtonSegment(
                value: 'teacher',
                label: Text('Öğretmen'),
                icon: Icon(Icons.school),
              ),
            ],
            selected: {_role},
            onSelectionChanged: (value) {
              setState(() => _role = value.first);
            },
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Ad Soyad',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'E-posta',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Şifre',
              border: OutlineInputBorder(),
            ),
          ),
          if (isStudent) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _studentNumberController,
              decoration: const InputDecoration(
                labelText: 'Öğrenci No',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _departmentController,
              decoration: const InputDecoration(
                labelText: 'Bölüm',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _classNameController,
              decoration: const InputDecoration(
                labelText: 'Sınıf',
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 55,
            child: FilledButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('Kayıt Ol'),
            ),
          ),
        ],
      ),
    );
  }
}       