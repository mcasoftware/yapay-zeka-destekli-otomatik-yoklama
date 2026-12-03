import 'package:flutter/material.dart';

import '../services/api_service.dart';

class StudentEditScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentEditScreen({
    super.key,
    required this.student,
  });

  @override
  State<StudentEditScreen> createState() => _StudentEditScreenState();
}

class _StudentEditScreenState extends State<StudentEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _studentNumberController;
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _classNameController;
  late final TextEditingController _emailController;

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    _studentNumberController =
        TextEditingController(text: widget.student['student_number'] ?? '');
    _firstNameController =
        TextEditingController(text: widget.student['first_name'] ?? '');
    _lastNameController =
        TextEditingController(text: widget.student['last_name'] ?? '');
    _departmentController =
        TextEditingController(text: widget.student['department'] ?? '');
    _classNameController =
        TextEditingController(text: widget.student['class_name'] ?? '');
    _emailController =
        TextEditingController(text: widget.student['email'] ?? '');
  }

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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await ApiService().updateStudent(
        studentId: widget.student['id'],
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Öğrenci güncellendi.')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Düzenle'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _studentNumberController,
                  decoration: _decoration('Öğrenci No'),
                  validator: (v) => v == null || v.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _firstNameController,
                  decoration: _decoration('Ad'),
                  validator: (v) => v == null || v.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _lastNameController,
                  decoration: _decoration('Soyad'),
                  validator: (v) => v == null || v.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _departmentController,
                  decoration: _decoration('Bölüm'),
                  validator: (v) => v == null || v.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _classNameController,
                  decoration: _decoration('Sınıf'),
                  validator: (v) => v == null || v.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  decoration: _decoration('E-posta'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _loading ? null : _save,
                    icon: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: const Text('Kaydet'),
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