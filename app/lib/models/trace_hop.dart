class TraceHop {
  final int hop;
  final String ip;
  final double rttMs;
  final String? hostname;

  const TraceHop({
    required this.hop,
    required this.ip,
    required this.rttMs,
    this.hostname,
  });

  factory TraceHop.fromJson(Map<String, dynamic> j) => TraceHop(
    hop: j['hop'] as int,
    ip: j['ip'] as String,
    rttMs: (j['rtt_ms'] as num).toDouble(),
    hostname: j['host'] as String?,
  );
}
