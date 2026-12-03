import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

import 'lesson_report_screen.dart';
import '../models/lesson.dart';
import '../services/api_service.dart';
import 'attendance_result_screen.dart';

class LessonDetailScreen extends StatefulWidget {
  final int lessonId;

  const LessonDetailScreen({
    super.key,
    required this.lessonId,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  late Future<Lesson> _lessonFuture;
  bool _isStartingAttendance = false;

  @override
  void initState() {
    super.initState();
    _lessonFuture = ApiService().getLessonDetail(widget.lessonId);
  }

  String _dayToTurkish(String day) {
    switch (day.toLowerCase()) {
      case 'monday':
        return 'Pazartesi';
      case 'tuesday':
        return 'Salı';
      case 'wednesday':
        return 'Çarşamba';
      case 'thursday':
        return 'Perşembe';
      case 'friday':
        return 'Cuma';
      case 'saturday':
        return 'Cumartesi';
      case 'sunday':
        return 'Pazar';
      default:
        return day;
    }
  }

  Future<ImageSource?> _selectImageSource() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              children: [
                const ListTile(
                  title: Text(
                    'Yoklama Fotoğrafı',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    kIsWeb
                        ? 'Chrome üzerinde kamera yerine fotoğraf dosyası seç.'
                        : 'Kamera ile çek veya galeriden seç.',
                  ),
                ),

                if (!kIsWeb)
                  ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.camera_alt),
                    ),
                    title: const Text('Kamera ile Fotoğraf Çek'),
                    onTap: () {
                      Navigator.pop(context, ImageSource.camera);
                    },
                  ),

                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.photo_library),
                  ),
                  title: Text(
                    kIsWeb
                        ? 'Fotoğraf Dosyası Seç'
                        : 'Galeriden Fotoğraf Seç',
                  ),
                  onTap: () {
                    Navigator.pop(context, ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _startAttendance(Lesson lesson) async {
    final source = await _selectImageSource();

    if (source == null) return;

    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: source,
      imageQuality: 90,
    );

    if (image == null) return;

    setState(() {
      _isStartingAttendance = true;
    });

    try {
      final result = await ApiService().startAttendance(
        lessonId: lesson.id,
        image: image,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AttendanceResultScreen(result: result),
        ),
      );

      setState(() {
        _lessonFuture = ApiService().getLessonDetail(widget.lessonId);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Yoklama alınamadı: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isStartingAttendance = false;
        });
      }
    }
  }

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Lesson>(
        future: _lessonFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Ders Detayı')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(snapshot.error.toString()),
                ),
              ),
            );
          }

          final lesson = snapshot.data!;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 190,
                pinned: true,
                title: Text(lesson.lessonCode),
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1E3A8A),
                          Color(0xFF2563EB),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        lesson.lessonName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _infoCard(
                        icon: Icons.calendar_month,
                        title: 'Ders Günü',
                        value: _dayToTurkish(lesson.day),
                      ),
                      _infoCard(
                        icon: Icons.access_time,
                        title: 'Ders Saati',
                        value: '${lesson.startTime} - ${lesson.endTime}',
                      ),
                      _infoCard(
                        icon: Icons.groups,
                        title: 'Kayıtlı Öğrenci',
                        value: '${lesson.studentsCount}',
                      ),
                      _infoCard(
                        icon: Icons.fact_check,
                        title: 'Toplam Yoklama',
                        value: '${lesson.attendancesCount}',
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isStartingAttendance
                              ? null
                              : () => _startAttendance(lesson),
                          icon: _isStartingAttendance
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.camera_alt),
                          label: Text(
                            _isStartingAttendance
                                ? 'Yoklama Alınıyor...'
                                : 'Yoklama Başlat',
                                
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        height: 54,
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LessonReportScreen(
                                  lessonId: lesson.id,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.analytics),
                          label: const Text(
                            'Katılım Raporu',
                            style: TextStyle(fontSize: 17),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}