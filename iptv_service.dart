import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_account.dart';

class IptvService {
  // قائمة السيرفرات المدمجة لاختيار السيرفر تلقائياً بناءً على بيانات الاشتراك
  static final List<Map<String, String>> _configuredServers = [
    {'name': 'Neo4K VIP Server', 'url': 'http://server1.example.com:8080'},
    {'name': 'MoonPlayer Pro Server', 'url': 'http://server2.example.com:8080'},
    {'name': 'Shamna Original Server', 'url': 'http://server3.example.com:8080'},
  ];

  static Future<ServerAccount?> autoLogin(String username, String password) async {
    for (final server in _configuredServers) {
      try {
        final uri = Uri.parse(
          '${server['url']}/player_api.php?username=$username&password=$password',
        );
        final response = await http.get(uri).timeout(const Duration(seconds: 5));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['user_info'] != null && data['user_info']['auth'] == 1) {
            final account = ServerAccount(
              serverName: server['name']!,
              hostUrl: server['url']!,
              username: username,
              password: password,
              expiryDate: data['user_info']['exp_date']?.toString() ?? 'نشط',
            );
            await saveAccount(account);
            return account;
          }
        }
      } catch (_) {
        // الانتقال للسيرفر التالي في حال عدم الاستجابة
      }
    }
    return null;
  }

  static Future<void> saveAccount(ServerAccount account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_account', jsonEncode(account.toJson()));
  }

  static Future<ServerAccount?> getSavedAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_account');
    if (raw == null) return null;
    return ServerAccount.fromJson(jsonDecode(raw));
  }

  static Future<double> measureSpeedMbps() async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await http
          .get(Uri.parse('https://speed.cloudflare.com/__down?bytes=5000000'))
          .timeout(const Duration(seconds: 10));
      stopwatch.stop();
      if (response.statusCode == 200 && stopwatch.elapsedMilliseconds > 0) {
        final bits = response.bodyBytes.length * 8;
        final seconds = stopwatch.elapsedMilliseconds / 1000.0;
        return (bits / seconds) / (1024 * 1024);
      }
    } catch (_) {}
    return 0.0;
  }
}
