class ServiceResult {
  final int port;
  final String service;
  final String version;
  final String? osGuess;
  final List<String> scripts;

  const ServiceResult({
    required this.port,
    required this.service,
    required this.version,
    this.osGuess,
    this.scripts = const [],
  });

  factory ServiceResult.fromJson(Map<String, dynamic> j) => ServiceResult(
    port: j['port'] as int,
    service: j['service'] as String,
    version: j['version'] as String? ?? '',
    osGuess: j['os_guess'] as String?,
    scripts: (j['scripts'] as List?)?.cast<String>() ?? const [],
  );
}
