import 'package:flutter/material.dart';
import '../models/device.dart';
import '../models/port_result.dart';
import '../models/trace_hop.dart';
import '../models/service_result.dart';
import '../models/exploit_result.dart';
import '../models/crack_attempt.dart';
import '../models/mitm_flow.dart';
import '../models/forge_packet.dart';
import '../widgets/export/console_view.dart';

class ConsoleFormatters {
  // ── nmap -sn style ────────────────────────────────────────────
  static ConsoleLine discovery(Device d) {
    final buf = StringBuffer();
    buf.writeln(
      'Nmap scan report for ${d.hostname.isNotEmpty ? d.hostname : d.ip}',
    );
    buf.writeln('Host is up.');
    if (d.mac.isNotEmpty) buf.writeln('MAC Address: ${d.mac}');
    if (d.vendor.isNotEmpty) buf.writeln('Vendor: ${d.vendor}');
    if (d.hostname.isNotEmpty) buf.writeln('Hostname: ${d.hostname}');
    buf.write('IP: ${d.ip}');
    return ConsoleLine(buf.toString(), color: const Color(0xFF7FD1FF));
  }

  // ── nmap -sS style ────────────────────────────────────────────
  static ConsoleLine port(PortResult p) {
    final portCol = p.port.toString().padRight(8);
    final stateCol = p.state.toUpperCase().padRight(8);
    final svcCol = (p.service ?? '').padRight(14);
    final ver = p.version ?? '';
    final color = p.state == 'open' ? const Color(0xFF66FF88) : null;
    return ConsoleLine('$portCol$stateCol$svcCol$ver', color: color);
  }

  // ── traceroute style ──────────────────────────────────────────
  static ConsoleLine hop(TraceHop h) {
    final hopCol = h.hop.toString().padLeft(2).padRight(4);
    final ipCol = h.ip.padRight(18);
    final rtt = '${h.rttMs.toStringAsFixed(3)} ms'.padRight(12);
    final host = h.hostname ?? '';
    return ConsoleLine(
      '$hopCol$ipCol$rtt$host',
      color: const Color(0xFFD6E0F0),
    );
  }

  // ── nmap -sV style ────────────────────────────────────────────
  static List<ConsoleLine> service(ServiceResult s) {
    final lines = <ConsoleLine>[];
    lines.add(
      ConsoleLine(
        '${s.port}/tcp  open  ${s.service.padRight(14)} ${s.version}',
        color: const Color(0xFF66FF88),
      ),
    );
    if (s.osGuess != null) {
      lines.add(
        ConsoleLine('|  OS: ${s.osGuess}', color: const Color(0xFFAAAAAA)),
      );
    }
    for (final script in s.scripts) {
      lines.add(ConsoleLine('|_ $script', color: const Color(0xFFAAAAAA)));
    }
    return lines;
  }

  // ── searchsploit style ────────────────────────────────────────
  static List<ConsoleLine> exploit(ExploitResult e) {
    final sevColor = switch (e.severity.toLowerCase()) {
      'critical' => const Color(0xFFFF5555),
      'high' => const Color(0xFFFFA040),
      'medium' => const Color(0xFFFFE066),
      _ => const Color(0xFF66FF88),
    };
    return [
      ConsoleLine('${e.id.padRight(18)}| ${e.title}', color: sevColor),
      ConsoleLine(
        '${''.padRight(18)}| ${e.source} · ${e.severity.toUpperCase()} · ${e.url}',
        color: const Color(0xFFAAAAAA),
      ),
    ];
  }

  // ── hydra style ───────────────────────────────────────────────
  static ConsoleLine crack(CrackAttempt a, String target) {
    if (a.success) {
      return ConsoleLine(
        '[DATA] host: $target  login: ${a.username}  password: ${a.password}',
        color: const Color(0xFF66FF88),
      );
    }
    return ConsoleLine(
      '[ATTEMPT ${a.attempt.toString().padLeft(4, '0')}] ${a.username}:${a.password}',
      color: const Color(0xFF888888),
    );
  }

  // ── mitmproxy style ───────────────────────────────────────────
  static ConsoleLine mitm(MitmFlow f) {
    final t =
        '${f.time.hour.toString().padLeft(2, '0')}:'
        '${f.time.minute.toString().padLeft(2, '0')}:'
        '${f.time.second.toString().padLeft(2, '0')}';
    final color = switch (f.kind) {
      MitmFlowKind.credential => const Color(0xFFFFA040),
      MitmFlowKind.injected => const Color(0xFFB060FF),
      MitmFlowKind.dnsSpoof => const Color(0xFFFFE066),
      MitmFlowKind.dropped => const Color(0xFFFF5555),
      MitmFlowKind.request => const Color(0xFF7FD1FF),
    };
    return ConsoleLine('[$t] ${f.summary}', color: color);
  }

  // ── tcpdump style ─────────────────────────────────────────────
  static ConsoleLine forge(ForgePacketResult p, String target) {
    final proto = p.protocol.toUpperCase();
    final response = p.response ?? '';
    final line =
        '> $proto  → $target:${p.dstPort}  [packet ${p.index}]  $response';
    return ConsoleLine(
      line,
      color: p.response != null
          ? const Color(0xFFFFE066)
          : const Color(0xFF7FD1FF),
    );
  }
}
