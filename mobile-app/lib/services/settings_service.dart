import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kServerIpKey = 'server_ip';
  static const _kServerPortKey = 'server_port';

  static const defaultIp = '127.0.0.1';
  static const defaultPort = '8000';

  Future<(String ip, String port)> load() async {
    final prefs = await SharedPreferences.getInstance();
    final ip = prefs.getString(_kServerIpKey) ?? defaultIp;
    final port = prefs.getString(_kServerPortKey) ?? defaultPort;
    return (ip, port);
  }

  Future<void> save({required String ip, required String port}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kServerIpKey, ip.trim());
    await prefs.setString(_kServerPortKey, port.trim());
  }
}
