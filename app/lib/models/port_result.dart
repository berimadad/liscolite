class PortResult {
  final int port;
  final String state; // open / closed / filtered
  final String? service; // ssh, http, etc.
  final String? version; // OpenSSH 9.6, nginx 1.24, etc.

  const PortResult({
    required this.port,
    required this.state,
    this.service,
    this.version,
  });

  factory PortResult.fromJson(Map<String, dynamic> j) => PortResult(
    port: j['port'] as int,
    state: j['state'] as String,
    service: j['service'] as String?,
    version: j['version'] as String?,
  );
}
