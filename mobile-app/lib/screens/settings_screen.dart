import 'package:flutter/material.dart';

import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ipCtrl = TextEditingController();
  final portCtrl = TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = SettingsService();
    final (ip, port) = await service.load();

    ipCtrl.text = ip;
    portCtrl.text = port;

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> _saveSettings() async {
    final ip = ipCtrl.text.trim();
    final port = portCtrl.text.trim();

    if (ip.isEmpty || port.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('IP ve Port boş olamaz.')),
      );
      return;
    }

    await SettingsService().save(ip: ip, port: port);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kaydedildi: $ip:$port')),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    ipCtrl.dispose();
    portCtrl.dispose();
    super.dispose();
  }

  String _helperText() {
    return 'Chrome: 127.0.0.1\n'
        'Android emülatör: 10.0.2.2\n'
        'Fiziksel telefon: bilgisayar IP adresi\n'
        'Port: 8000';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: ipCtrl,
                    decoration: InputDecoration(
                      labelText: 'Sunucu IP',
                      helperText: _helperText(),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: portCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.save),
                      label: const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}