import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../models/service_result.dart';
import '../../services/api_client.dart';
import '../../services/settings_service.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class ServiceInspectorScreen extends StatefulWidget {
  final String target;
  const ServiceInspectorScreen({super.key, required this.target});

  @override
  State<ServiceInspectorScreen> createState() => _ServiceInspectorScreenState();
}

class _ServiceInspectorScreenState extends State<ServiceInspectorScreen> {
  final List<ServiceResult> _results = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  StreamSubscription? _sub;
  WebSocketChannel? _ws;
  bool _running = false;
  ViewStyle _style = ViewStyle.normal;

  Future<ApiClient> _client() async {
    final svc = SettingsService();
    final host = await svc.getHost();
    final token = await svc.getToken();
    return ApiClient(host: host, token: token);
  }

  Future<void> _run() async {
    setState(() {
      _results.clear();
      _running = true;
    });
    _sub?.cancel();

    final client = await _client();
    _ws = client.openWs('/ws/services', {
      'target': widget.target,
      'ports': '1-1000',
    });

    _sub = _ws!.stream.listen(
      (event) {
        final msg = jsonDecode(event as String) as Map<String, dynamic>;
        final type = msg['type'] as String?;
        if (type == 'service') {
          final s = ServiceResult.fromJson(
            msg['service'] as Map<String, dynamic>,
          );
          setState(() => _results.add(s));
          _autoScroll();
        } else if (type == 'done') {
          setState(() => _running = false);
        } else if (type == 'error') {
          setState(() => _running = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Inspect error: ${msg['message']}'),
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
    _ws?.sink.close();
    _ws = null;
    setState(() => _running = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ws?.sink.close();
    _scroll.dispose();
    _consoleScroll.dispose();
    super.dispose();
  }

  String _baseName() => 'services_${widget.target.replaceAll('.', '-')}';

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final consoleLines = <ConsoleLine>[
      for (final s in _results) ...ConsoleFormatters.service(s),
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'TARGET  ${widget.target}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: const Icon(Icons.memory),
                  label: Text(_running ? 'INSPECTING…' : 'RUN DEEP SCAN'),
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
          Row(
            children: [
              ExportActions(
                baseName: _baseName(),
                toCopy: () =>
                    _results.isEmpty ? null : ExportFormatters.txt(_results),
                toJson: () =>
                    _results.isEmpty ? null : ExportFormatters.json(_results),
                toCsv: () =>
                    _results.isEmpty ? null : ExportFormatters.csv(_results),
                toText: () =>
                    _results.isEmpty ? null : ExportFormatters.txt(_results),
              ),
              const Spacer(),
              ViewStyleToggle(
                current: _style,
                onChanged: (s) => setState(() => _style = s),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _style == ViewStyle.console
                ? ConsoleView(
                    scrollController: _consoleScroll,
                    scanning: _running,
                    emptyMessage: 'No output yet. Tap RUN DEEP SCAN.',
                    lines: consoleLines,
                  )
                : StreamLogView(
                    scanning: _running,
                    scrollController: _scroll,
                    emptyMessage:
                        'Tap RUN DEEP SCAN for OS + service fingerprinting',
                    entries: _results
                        .map(
                          (s) => Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            color: c.surface,
                            child: ExpansionTile(
                              title: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primary.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '${s.port}',
                                      style: TextStyle(
                                        color: c.primary,
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    s.service,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                s.version,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              children: [
                                if (s.osGuess != null && s.osGuess!.isNotEmpty)
                                  ListTile(
                                    dense: true,
                                    leading: const Icon(
                                      Icons.computer,
                                      size: 18,
                                    ),
                                    title: Text(
                                      'OS: ${s.osGuess}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                for (final script in s.scripts)
                                  ListTile(
                                    dense: true,
                                    leading: const Icon(
                                      Icons.terminal,
                                      size: 18,
                                    ),
                                    title: Text(
                                      script,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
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
