import 'dart:async';
import '../models/trace_hop.dart';

class MockTraceService {
  /// Emits hops one by one with realistic delay.
  static Stream<TraceHop> trace(String target) async* {
    final hops = [
      TraceHop(hop: 1, ip: '10.88.202.1', rttMs: 0.8, hostname: 'gateway.lan'),
      TraceHop(hop: 2, ip: '10.10.0.1', rttMs: 3.2),
      TraceHop(hop: 3, ip: '172.16.0.1', rttMs: 8.7),
      TraceHop(
        hop: 4,
        ip: '62.115.33.4',
        rttMs: 14.1,
        hostname: 'ae12.edge.telia.net',
      ),
      TraceHop(
        hop: 5,
        ip: '213.155.130.10',
        rttMs: 22.4,
        hostname: 'te-1-2.core.cloudflare.com',
      ),
      TraceHop(
        hop: 6,
        ip: '104.16.132.229',
        rttMs: 24.9,
        hostname: 'cloudflare.com',
      ),
      TraceHop(hop: 7, ip: target, rttMs: 25.3),
    ];
    for (final h in hops) {
      await Future.delayed(const Duration(milliseconds: 400));
      yield h;
    }
  }
}
