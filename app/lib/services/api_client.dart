import 'dart:async';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ApiClient {
  final Dio _dio;
  final String _host;
  final String _token;

  ApiClient({required String host, required String token})
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'http://$host',
          headers: {'Authorization': 'Bearer $token'},
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
      _host = host,
      _token = token;

  Future<Map<String, dynamic>> health() async {
    final r = await _dio.get('/health');
    return Map<String, dynamic>.from(r.data);
  }

  /// Opens a WebSocket to the given path, with optional query params.
  WebSocketChannel openWs(String path, [Map<String, String>? query]) {
    final qs = (query != null && query.isNotEmpty)
        ? '?${Uri(queryParameters: query).query}'
        : '';
    return WebSocketChannel.connect(Uri.parse('ws://$_host$path$qs'));
  }
}
