class Device {
  final String ip;
  final String mac;
  final String hostname;
  final String vendor;
  final String osGuess;
  final DateTime lastSeen;

  const Device({
    required this.ip,
    required this.mac,
    required this.hostname,
    required this.vendor,
    required this.osGuess,
    required this.lastSeen,
  });

  factory Device.fromJson(Map<String, dynamic> j) => Device(
    ip: j['ip'] as String,
    mac: j['mac'] as String,
    hostname: j['hostname'] as String? ?? '',
    vendor: j['vendor'] as String? ?? '',
    osGuess: j['os_guess'] as String? ?? '',
    lastSeen:
        DateTime.tryParse(j['last_seen'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'ip': ip,
    'mac': mac,
    'hostname': hostname,
    'vendor': vendor,
    'os_guess': osGuess,
    'last_seen': lastSeen.toIso8601String(),
  };
}
