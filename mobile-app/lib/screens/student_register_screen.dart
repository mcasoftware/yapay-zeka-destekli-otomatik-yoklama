import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'student_photo_upload_screen.dart';

class StudentRegisterScreen extends StatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  State<StudentRegisterScreen> createState() => _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends State<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _studentNumberController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _departmentController = TextEditingController(text: 'Bilgisayar Muhendisligi');
  final _classNameController = TextEditingController(text: '4');
  final _emailController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _studentNumberController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _departmentController.dispose();
    _classNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final student = await ApiService().createStudent(
        studentNumber: _studentNumberController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        department: _departmentController.text.trim(),
        className: _classNameController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StudentPhotoUploadScreen(student: student),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Öğrenci eklenemedi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool requiredField = true,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: requiredField
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label boş bırakılamaz';
              }
              return null;
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Kayıt'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Yeni Öğrenci Bilgileri',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _input(
                  controller: _studentNumberController,
                  label: 'Öğrenci Numarası',
                  icon: Icons.badge,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _firstNameController,
                  label: 'Ad',
                  icon: Icons.person,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _lastNameController,
                  label: 'Soyad',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _departmentController,
                  label: 'Bölüm',
                  icon: Icons.school,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _classNameController,
                  label: 'Sınıf',
                  icon: Icons.class_,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _emailController,
                  label: 'E-posta',
                  icon: Icons.email,
                  requiredField: false,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 54,
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveStudent,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSaving ? 'Kaydediliyor...' : 'Öğrenciyi Kaydet',
                      style: const TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}