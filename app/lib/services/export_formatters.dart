import 'dart:convert';
import '../models/device.dart';
import '../models/port_result.dart';
import '../models/trace_hop.dart';
import '../models/service_result.dart';
import '../models/exploit_result.dart';
import '../models/crack_attempt.dart';
import '../models/mitm_flow.dart';
import '../models/forge_packet.dart';
import '../models/session_record.dart';

class ExportFormatters {
  static String json(List<dynamic> items) => const JsonEncoder.withIndent(
    '  ',
  ).convert(items.map((e) => _toMap(e)).toList());

  static String txt(List<dynamic> items) => items
      .map(
        (e) =>
            _toMap(e).entries.map((kv) => '${kv.key}: ${kv.value}').join('\n'),
      )
      .join('\n---\n');

  static String csv(List<dynamic> items) {
    if (items.isEmpty) return '';
    final rows = items.map((e) => _toMap(e)).toList();
    final cols = rows.first.keys.toList();
    final buf = StringBuffer()..writeln(cols.join(','));
    for (final r in rows) {
      buf.writeln(cols.map((c) => _csv(r[c]?.toString() ?? '')).join(','));
    }
    return buf.toString();
  }

  static String _csv(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }

  static Map<String, dynamic> _toMap(dynamic item) {
    if (item is Device) {
      return {
        'ip': item.ip,
        'mac': item.mac,
        'hostname': item.hostname,
        'vendor': item.vendor,
        'os_guess': item.osGuess,
        'last_seen': item.lastSeen.toIso8601String(),
      };
    }
    if (item is PortResult) {
      return {
        'port': item.port,
        'state': item.state,
        'service': item.service ?? '',
        'version': item.version ?? '',
      };
    }
    if (item is TraceHop) {
      return {
        'hop': item.hop,
        'ip': item.ip,
        'rtt_ms': item.rttMs,
        'hostname': item.hostname ?? '',
      };
    }
    if (item is ServiceResult) {
      return {
        'port': item.port,
        'service': item.service,
        'version': item.version,
        'os_guess': item.osGuess ?? '',
        'scripts': item.scripts.join(' | '),
      };
    }
    if (item is ExploitResult) {
      return {
        'id': item.id,
        'title': item.title,
        'source': item.source,
        'url': item.url,
        'severity': item.severity,
      };
    }
    if (item is CrackAttempt) {
      return {
        'attempt': item.attempt,
        'username': item.username,
        'password': item.password,
        'success': item.success,
      };
    }
    if (item is MitmFlow) {
      return {
        'time': item.time.toIso8601String(),
        'kind': item.kind.name,
        'summary': item.summary,
      };
    }
    if (item is ForgePacketResult) {
      return {
        'index': item.index,
        'protocol': item.protocol,
        'dst_port': item.dstPort,
        'sent': item.sent,
        'response': item.response ?? '',
      };
    }
    if (item is SessionRecord) {
      return {
        'id': item.id,
        'target': item.target,
        'created': item.created.toIso8601String(),
        'status': item.status,
        'findings_count': item.findingsCount,
        'credentials_count': item.credentialsCount,
      };
    }
    return {'value': item.toString()};
  }
}
