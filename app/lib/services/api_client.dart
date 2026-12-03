import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;
  ApiClient({required String host, required String token})
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'http://$host',
          headers: {'Authorization': 'Bearer $token'},
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  Future<Map<String, dynamic>> health() async {
    final r = await _dio.get('/health');
    return Map<String, dynamic>.from(r.data);
  }
}
