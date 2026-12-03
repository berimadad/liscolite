import 'dart:async';
import 'dart:math';
import '../models/service_result.dart';
import '../models/exploit_result.dart';
import '../models/crack_attempt.dart';
import '../models/mitm_flow.dart';
import '../models/session_record.dart';
import '../models/forge_packet.dart';

class MockServices {
  // ── SERVICES ────────────────────────────────────────────────────
  static Stream<ServiceResult> services(String target) async* {
    final items = [
      ServiceResult(
        port: 22,
        service: 'ssh',
        version: 'OpenSSH 9.6p1',
        osGuess: 'Linux 5.15',
        scripts: [
          'ssh-hostkey: RSA 3072, ED25519 256',
          'ssh-auth-methods: publickey,password',
        ],
      ),
      ServiceResult(
        port: 80,
        service: 'http',
        version: 'nginx 1.24.0',
        osGuess: 'Linux 5.15',
        scripts: ['http-title: Welcome', 'http-server-header: nginx/1.24.0'],
      ),
      ServiceResult(
        port: 443,
        service: 'https',
        version: 'nginx 1.24.0',
        osGuess: 'Linux 5.15',
        scripts: [
          'ssl-enum-ciphers: TLS 1.2, TLS 1.3',
          'http-title: Secure Site',
        ],
      ),
      ServiceResult(
        port: 445,
        service: 'microsoft-ds',
        version: 'Samba 4.19.2',
        osGuess: 'Linux 5.15',
        scripts: [
          'smb-os-discovery: Samba 4.19.2',
          'smb-security-mode: signing enabled',
        ],
      ),
      ServiceResult(
        port: 3306,
        service: 'mysql',
        version: 'MySQL 8.0.36',
        osGuess: 'Linux 5.15',
        scripts: ['mysql-info: protocol 10'],
      ),
    ];
    for (final s in items) {
      await Future.delayed(const Duration(milliseconds: 400));
      yield s;
    }
  }

  // ── EXPLOITS ────────────────────────────────────────────────────
  static Stream<ExploitResult> exploits(String query) async* {
    final all = [
      ExploitResult(
        id: 'CVE-2023-38408',
        title: 'OpenSSH ssh-agent RCE via PKCS#11',
        source: 'CVE',
        url: 'https://nvd.nist.gov/vuln/detail/CVE-2023-38408',
        severity: 'critical',
      ),
      ExploitResult(
        id: 'EDB-50522',
        title: 'nginx 1.24.0 buffer overflow',
        source: 'searchsploit',
        url: 'https://www.exploit-db.com/exploits/50522',
        severity: 'high',
      ),
      ExploitResult(
        id: 'CVE-2021-44142',
        title: 'Samba 4.19 out-of-bounds heap write',
        source: 'CVE',
        url: 'https://nvd.nist.gov/vuln/detail/CVE-2021-44142',
        severity: 'critical',
      ),
      ExploitResult(
        id: 'EDB-50894',
        title: 'MySQL 8.0.36 auth bypass',
        source: 'searchsploit',
        url: 'https://www.exploit-db.com/exploits/50894',
        severity: 'medium',
      ),
      ExploitResult(
        id: 'CVE-2024-23897',
        title: 'Jenkins 2.x arbitrary file read',
        source: 'CVE',
        url: 'https://nvd.nist.gov/vuln/detail/CVE-2024-23897',
        severity: 'high',
      ),
    ];
    for (final e in all) {
      await Future.delayed(const Duration(milliseconds: 300));
      yield e;
    }
  }

  // ── CRACKER ─────────────────────────────────────────────────────
  static Stream<CrackAttempt> crack(String target, String service) async* {
    final users = ['admin', 'root', 'user', 'administrator', 'test'];
    final passes = [
      '123456',
      'password',
      'admin',
      'letmein',
      'qwerty',
      'toor',
      'root123',
      'P@ssw0rd',
    ];
    var i = 0;
    for (final u in users) {
      for (final p in passes) {
        i++;
        await Future.delayed(const Duration(milliseconds: 180));
        final hit =
            (u == 'admin' && p == 'admin') || (u == 'root' && p == 'toor');
        yield CrackAttempt(attempt: i, username: u, password: p, success: hit);
        if (hit) return;
      }
    }
  }

  // ── MITM ────────────────────────────────────────────────────────
  static Stream<MitmFlow> mitm(
    String target,
    Set<String> addons,
    bool httpsEnabled,
  ) async* {
    final rand = Random();
    final log = [
      (MitmFlowKind.request, 'GET http://example.com/login → 200 OK (1.2 KB)'),
      (
        MitmFlowKind.credential,
        'POST http://testphp.vulnweb.com/login — user=admin pass=hunter2',
      ),
      (MitmFlowKind.dnsSpoof, 'DNS: facebook.com → 10.88.202.20 (spoofed)'),
      (
        MitmFlowKind.injected,
        'Injected JS into http://example.com (script tag, 340 B)',
      ),
      (
        MitmFlowKind.request,
        'GET https://github.com → TLS passthrough (no pin)',
      ),
      (MitmFlowKind.credential, 'Captured HTTPS basic auth: bob:correcthorse'),
      (
        MitmFlowKind.dropped,
        'Dropped TCP from 10.88.202.45:51244 → 1.1.1.1:443 (kill rule)',
      ),
    ];
    var i = 0;
    while (true) {
      await Future.delayed(Duration(milliseconds: 600 + rand.nextInt(800)));
      final kind = log[i % log.length];
      yield MitmFlow(time: DateTime.now(), kind: kind.$1, summary: kind.$2);
      i++;
    }
  }

  // ── SESSIONS ────────────────────────────────────────────────────
  static List<SessionRecord> sessions() => [
    SessionRecord(
      id: 'a1b2c3d4',
      target: '10.88.202.20',
      created: DateTime.now().subtract(const Duration(hours: 2)),
      status: 'closed',
      findingsCount: 3,
      credentialsCount: 2,
    ),
    SessionRecord(
      id: 'e5f6a7b8',
      target: '10.88.202.31',
      created: DateTime.now().subtract(const Duration(minutes: 14)),
      status: 'active',
      findingsCount: 1,
      credentialsCount: 0,
    ),
  ];

  // ── FORGE ───────────────────────────────────────────────────────
  static Stream<ForgePacketResult> forge(
    String target,
    String protocol,
    int dstPort,
    int count,
  ) async* {
    for (var i = 1; i <= count; i++) {
      await Future.delayed(const Duration(milliseconds: 250));
      yield ForgePacketResult(
        index: i,
        protocol: protocol,
        dstPort: dstPort,
        sent: true,
        response: i % 3 == 0 ? 'RST from $target:$dstPort' : null,
      );
    }
  }
}
