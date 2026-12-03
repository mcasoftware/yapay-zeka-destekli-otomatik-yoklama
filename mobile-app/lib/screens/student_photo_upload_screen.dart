import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/student.dart';
import '../services/api_service.dart';

class StudentPhotoUploadScreen extends StatefulWidget {
  final Student student;

  const StudentPhotoUploadScreen({
    super.key,
    required this.student,
  });

  @override
  State<StudentPhotoUploadScreen> createState() =>
      _StudentPhotoUploadScreenState();
}

class _StudentPhotoUploadScreenState extends State<StudentPhotoUploadScreen> {
  final ImagePicker _picker = ImagePicker();

  List<XFile> _photos = [];
  bool _isUploading = false;

  Future<void> _pickPhotos() async {
    final photos = await _picker.pickMultiImage(
      imageQuality: 90,
    );

    if (photos.isEmpty) return;

    setState(() {
      _photos = photos.take(5).toList();
    });
  }

  Future<void> _uploadPhotos() async {
    if (_photos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En az 1 fotoğraf seçmelisin.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await ApiService().uploadStudentPhotos(
        studentId: widget.student.id,
        photos: _photos,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotoğraflar yüklendi ve AI embedding oluşturuldu.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fotoğraflar yüklenemedi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenci Fotoğrafları'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(
                '${student.firstName} ${student.lastName}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(student.studentNumber),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Yüz tanıma için en fazla 5 fotoğraf seç.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isUploading ? null : _pickPhotos,
            icon: const Icon(Icons.photo_library),
            label: const Text('Fotoğraf Seç'),
          ),
          const SizedBox(height: 16),
          if (_photos.isNotEmpty)
            Text(
              '${_photos.length} fotoğraf seçildi.',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isUploading ? null : _uploadPhotos,
              icon: _isUploading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(
                _isUploading ? 'Yükleniyor...' : 'Fotoğrafları Yükle',
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ),
        ],
      ),
    );
  }
}