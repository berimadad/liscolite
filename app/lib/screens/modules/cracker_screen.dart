import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/crack_attempt.dart';
import '../../services/mock_services.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/responsive_row.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class CrackerScreen extends StatefulWidget {
  final String target;
  const CrackerScreen({super.key, required this.target});

  @override
  State<CrackerScreen> createState() => _CrackerScreenState();
}

class _CrackerScreenState extends State<CrackerScreen> {
  final List<CrackAttempt> _attempts = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  StreamSubscription<CrackAttempt>? _sub;
  bool _running = false;
  String _service = 'ssh';
  ViewStyle _style = ViewStyle.normal;

  Future<void> _run() async {
    setState(() {
      _attempts.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockServices.crack(widget.target, _service).listen(
      (a) {
        setState(() => _attempts.add(a));
        _autoScroll();
      },
      onDone: () {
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
    super.dispose();
  }

  String _baseName() => 'crack_${widget.target.replaceAll('.', '-')}';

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
                width: 200,
                child: DropdownButtonFormField<String>(
                  initialValue: _service,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'ssh', child: Text('SSH')),
                    DropdownMenuItem(value: 'ftp', child: Text('FTP')),
                    DropdownMenuItem(value: 'smb', child: Text('SMB')),
                    DropdownMenuItem(value: 'rdp', child: Text('RDP')),
                    DropdownMenuItem(value: 'http', child: Text('HTTP form')),
                  ],
                  onChanged: _running
                      ? null
                      : (v) {
                          if (v != null) setState(() => _service = v);
                        },
                  decoration: const InputDecoration(
                    labelText: 'Service',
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
                  icon: const Icon(Icons.lock_open),
                  label: Text(_running ? 'CRACKING…' : 'START CRACK'),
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
                    _attempts.isEmpty ? null : ExportFormatters.txt(_attempts),
                toJson: () =>
                    _attempts.isEmpty ? null : ExportFormatters.json(_attempts),
                toCsv: () =>
                    _attempts.isEmpty ? null : ExportFormatters.csv(_attempts),
                toText: () =>
                    _attempts.isEmpty ? null : ExportFormatters.txt(_attempts),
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
                    emptyMessage: 'No output yet. Pick a service and start.',
                    lines: _attempts
                        .map((a) => ConsoleFormatters.crack(a, widget.target))
                        .toList(),
                  )
                : StreamLogView(
                    scanning: _running,
                    scrollController: _scroll,
                    emptyMessage:
                        'Multi-protocol brute-force — pick a service and start',
                    entries: _attempts
                        .map(
                          (a) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    '#${a.attempt}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                                SizedBox(
                                  width: 100,
                                  child: Text(
                                    a.username,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color: c.onSurface,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    a.password,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color: c.onSurface.withOpacity(0.6),
                                    ),
                                  ),
                                ),
                                Icon(
                                  a.success ? Icons.check_circle : Icons.cancel,
                                  size: 16,
                                  color: a.success
                                      ? Colors.greenAccent
                                      : c.onSurface.withOpacity(0.2),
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
