import 'dart:async';
import '../models/port_result.dart';

class MockPortScanService {
  /// Emits ports one by one — realistic, only open ports for compactness.
  static Stream<PortResult> scan(
    String target, {
    String ports = '1-1000',
  }) async* {
    final open = [
      PortResult(
        port: 22,
        state: 'open',
        service: 'ssh',
        version: 'OpenSSH 9.6',
      ),
      PortResult(
        port: 80,
        state: 'open',
        service: 'http',
        version: 'nginx 1.24.0',
      ),
      PortResult(
        port: 443,
        state: 'open',
        service: 'https',
        version: 'nginx 1.24.0',
      ),
      PortResult(
        port: 445,
        state: 'open',
        service: 'microsoft-ds',
        version: 'Samba 4.19',
      ),
      PortResult(
        port: 3306,
        state: 'open',
        service: 'mysql',
        version: 'MySQL 8.0.36',
      ),
      PortResult(
        port: 5432,
        state: 'open',
        service: 'postgresql',
        version: 'PostgreSQL 16.2',
      ),
      PortResult(
        port: 8080,
        state: 'open',
        service: 'http-proxy',
        version: 'Apache Tomcat 10.1',
      ),
    ];
    for (final p in open) {
      await Future.delayed(const Duration(milliseconds: 350));
      yield p;
    }
  }
}
