import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kHost = 'host';
  static const _kToken = 'token';

  Future<String> getHost() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kHost) ?? '127.0.0.1:8765';
  }

  Future<String> getToken() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_kToken) ?? '';
  }

  Future<void> saveConnection(String host, String token) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kHost, host);
    await p.setString(_kToken, token);
  }
}
