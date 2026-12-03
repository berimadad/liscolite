import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';
import '../services/settings_service.dart';

final settingsServiceProvider = Provider((ref) => SettingsService());

final connectionProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final svc = ref.watch(settingsServiceProvider);
  final host = await svc.getHost();
  final token = await svc.getToken();
  final client = ApiClient(host: host, token: token);
  return await client.health();
});
