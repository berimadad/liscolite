import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../models/port_result.dart';
import '../../services/api_client.dart';
import '../../services/settings_service.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/responsive_row.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class PortScanScreen extends StatefulWidget {
  final String target;
  const PortScanScreen({super.key, required this.target});

  @override
  State<PortScanScreen> createState() => _PortScanScreenState();
}

class _PortScanScreenState extends State<PortScanScreen> {
  final List<PortResult> _ports = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  final _rangeCtrl = TextEditingController(text: '1-1000');
  StreamSubscription? _sub;
  bool _running = false;
  ViewStyle _style = ViewStyle.normal;

  Future<void> _run() async {
    setState(() {
      _ports.clear();
      _running = true;
    });
    _sub?.cancel();

    final svc = SettingsService();
    final host = await svc.getHost();
    final token = await svc.getToken();
    final client = ApiClient(host: host, token: token);

    final ws = client.openWs('/ws/scan', {
      'target': widget.target,
      'ports': _rangeCtrl.text,
      'syn': 'false',
    });

    _sub = ws.stream.listen(
      (event) {
        final msg = jsonDecode(event as String) as Map<String, dynamic>;
        final type = msg['type'] as String?;
        if (type == 'port') {
          final p = PortResult.fromJson(msg['port'] as Map<String, dynamic>);
          setState(() => _ports.add(p));
          _autoScroll();
        } else if (type == 'done') {
          setState(() => _running = false);
        } else if (type == 'error') {
          setState(() => _running = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Scan error: ${msg['message']}'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        }
      },
      onDone: () {
        if (mounted) setState(() => _running = false);
      },
      onError: (_) {
        if (mounted) setState(() => _running = false);
      },
    );
  }

  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = _style == ViewStyle.normal ? _scroll : _consoleScroll;
      if (ctrl.hasClients) {
        ctrl.animateTo(
          ctrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _stop() {
    _sub?.cancel();
    setState(() => _running = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    _consoleScroll.dispose();
    _rangeCtrl.dispose();
    super.dispose();
  }

  String _baseName() => 'portscan_${widget.target.replaceAll('.', '-')}';

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponsiveRow(
            children: [
              Text(
                'TARGET  ${widget.target}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(
                width: 160,
                child: TextField(
                  controller: _rangeCtrl,
                  enabled: !_running,
                  style: Theme.of(context).textTheme.bodySmall,
                  decoration: const InputDecoration(
                    labelText: 'Ports',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: const Icon(Icons.search),
                  label: Text(_running ? 'SCANNING…' : 'START SCAN'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _running ? _stop : null,
                child: const Text('STOP'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Export + View toggle toolbar ────────────────────────
          Row(
            children: [
              ExportActions(
                baseName: _baseName(),
                toCopy: () =>
                    _ports.isEmpty ? null : ExportFormatters.txt(_ports),
                toJson: () =>
                    _ports.isEmpty ? null : ExportFormatters.json(_ports),
                toCsv: () =>
                    _ports.isEmpty ? null : ExportFormatters.csv(_ports),
                toText: () =>
                    _ports.isEmpty ? null : ExportFormatters.txt(_ports),
              ),
              const Spacer(),
              ViewStyleToggle(
                current: _style,
                onChanged: (s) => setState(() => _style = s),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (_ports.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${_ports.length} OPEN PORTS',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),

          // ── Body: normal or console ────────────────────────────
          Expanded(
            child: _style == ViewStyle.console
                ? ConsoleView(
                    scrollController: _consoleScroll,
                    scanning: _running,
                    emptyMessage: 'No output yet. Tap START SCAN.',
                    lines: _ports
                        .map((p) => ConsoleFormatters.port(p))
                        .toList(),
                  )
                : StreamLogView(
                    scanning: _running,
                    scrollController: _scroll,
                    emptyMessage: 'Tap START SCAN to scan ${widget.target}',
                    entries: _ports
                        .map(
                          (p) => Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: c.primary.withOpacity(0.1),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 60,
                                  child: Text(
                                    '${p.port}',
                                    style: TextStyle(
                                      color: c.primary,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 90,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.state == 'open'
                                          ? Colors.greenAccent.withOpacity(0.15)
                                          : c.onSurface.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      p.state,
                                      style: TextStyle(
                                        color: p.state == 'open'
                                            ? Colors.greenAccent
                                            : c.onSurface.withOpacity(0.6),
                                        fontSize: 11,
                                        fontFamily: 'monospace',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    p.version != null && p.version!.isNotEmpty
                                        ? '${p.service} · ${p.version}'
                                        : p.service ?? '',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
