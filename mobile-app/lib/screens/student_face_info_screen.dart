import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_user.dart';
import '../services/api_service.dart';

class StudentFaceInfoScreen extends StatefulWidget {
  final AppUser user;

  const StudentFaceInfoScreen({
    super.key,
    required this.user,
  });

  @override
  State<StudentFaceInfoScreen> createState() => _StudentFaceInfoScreenState();
}

class _StudentFaceInfoScreenState extends State<StudentFaceInfoScreen> {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  late Future<List<dynamic>> _future;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  void _loadPhotos() {
    final studentId = widget.user.studentId;

    if (studentId == null) {
      _future = Future.error('Öğrenci ID bulunamadı.');
    } else {
      _future = _apiService.getStudentPhotos(studentId);
    }
  }

  Future<void> _refresh() async {
    setState(_loadPhotos);
  }

  String _fileName(String path) {
    if (path.isEmpty) return 'Fotoğraf';
    return path.split('/').last;
  }

  Future<void> _showPhotoSourceOptions() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Fotoğraf Ekle',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.green),
                  title: const Text('Galeriden Seç'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.green),
                  title: const Text('Kameradan Çek'),
                  onTap: () {
                    Navigator.pop(context);
                    _takePhotoWithCamera();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickFromGallery() async {
    final studentId = widget.user.studentId;

    if (studentId == null) {
      _showMessage('Öğrenci ID bulunamadı.');
      return;
    }

    final photos = await _picker.pickMultiImage(imageQuality: 85);

    if (photos.isEmpty) return;

    await _uploadPhotos(studentId, photos);
  }

  Future<void> _takePhotoWithCamera() async {
    final studentId = widget.user.studentId;

    if (studentId == null) {
      _showMessage('Öğrenci ID bulunamadı.');
      return;
    }

    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (photo == null) return;

    await _uploadPhotos(studentId, [photo]);
  }

  Future<void> _uploadPhotos(int studentId, List<XFile> photos) async {
    setState(() {
      _isUploading = true;
    });

    try {
      await _apiService.uploadStudentPhotos(
        studentId: studentId,
        photos: photos,
      );

      _showMessage('Fotoğraf başarıyla yüklendi.');
      setState(_loadPhotos);
    } catch (e) {
      _showMessage('Fotoğraf yükleme hatası: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _deletePhoto(int photoId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Fotoğraf Sil'),
          content: const Text('Bu fotoğrafı silmek istiyor musun?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _apiService.deleteStudentPhoto(photoId);
      _showMessage('Fotoğraf silindi.');
      setState(_loadPhotos);
    } catch (e) {
      _showMessage('Silme hatası: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _photoImage(String photoUrl) {
    if (photoUrl.isEmpty) return _brokenImage();

    final fixedUrl = Uri.encodeFull(photoUrl);

    return Image.network(
      fixedUrl,
      width: double.infinity,
      height: 220,
      fit: BoxFit.cover,
      headers: const {'Accept': 'image/*'},
      errorBuilder: (context, error, stackTrace) {
        return _brokenImage();
      },
    );
  }

  Widget _brokenImage() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.green.withOpacity(0.08),
      child: const Icon(
        Icons.broken_image,
        color: Colors.green,
        size: 42,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f4fb),
      appBar: AppBar(
        title: const Text('Yüz Bilgilerim'),
        actions: [
          IconButton(
            onPressed: _isUploading ? null : _showPhotoSourceOptions,
            icon: const Icon(Icons.add_a_photo),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : _showPhotoSourceOptions,
        backgroundColor: Colors.green,
        icon: _isUploading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.add_a_photo),
        label: Text(_isUploading ? 'Yükleniyor...' : 'Fotoğraf Ekle'),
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

          final photos = snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.face, color: Colors.white, size: 42),
                      const SizedBox(height: 14),
                      const Text(
                        'Kayıtlı Yüz Fotoğraflarım',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${photos.length} adet fotoğraf kayıtlı',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (photos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text('Kayıtlı yüz fotoğrafı bulunamadı.'),
                    ),
                  )
                else
                  ...photos.map((photo) {
                    final int photoId = photo['id'];
                    final photoPath = photo['photo_path'] ?? '';
                    final photoUrl = photo['photo_url'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(22),
                                ),
                                child: _photoImage(photoUrl),
                              ),
                              Positioned(
                                top: 10,
                                right: 10,
                                child: CircleAvatar(
                                  backgroundColor: Colors.red,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _deletePhoto(photoId),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _fileName(photoPath),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 90),
              ],
            ),
          );
        },
      ),
    );
  }
}