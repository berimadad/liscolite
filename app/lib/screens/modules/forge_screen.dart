import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/forge_packet.dart';
import '../../services/mock_services.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/responsive_row.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class ForgeScreen extends StatefulWidget {
  final String target;
  const ForgeScreen({super.key, required this.target});

  @override
  State<ForgeScreen> createState() => _ForgeScreenState();
}

class _ForgeScreenState extends State<ForgeScreen> {
  final List<ForgePacketResult> _sent = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  final _portCtrl = TextEditingController(text: '80');
  final _countCtrl = TextEditingController(text: '5');
  final _payloadCtrl = TextEditingController(text: '48656c6c6f');
  String _protocol = 'tcp';
  StreamSubscription<ForgePacketResult>? _sub;
  bool _running = false;
  ViewStyle _style = ViewStyle.normal;

  Future<void> _run() async {
    final port = int.tryParse(_portCtrl.text) ?? 80;
    final count = int.tryParse(_countCtrl.text) ?? 5;
    setState(() {
      _sent.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockServices.forge(widget.target, _protocol, port, count).listen(
      (p) {
        setState(() => _sent.add(p));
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
    _portCtrl.dispose();
    _countCtrl.dispose();
    _payloadCtrl.dispose();
    super.dispose();
  }

  String _baseName() => 'forge_${widget.target.replaceAll('.', '-')}';

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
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
          ResponsiveRow(
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'tcp', label: Text('TCP')),
                  ButtonSegment(value: 'udp', label: Text('UDP')),
                ],
                selected: {_protocol},
                onSelectionChanged: _running
                    ? null
                    : (s) => setState(() => _protocol = s.first),
              ),
              TextField(
                controller: _portCtrl,
                enabled: !_running,
                decoration: const InputDecoration(
                  labelText: 'Port',
                  isDense: true,
                ),
              ),
              TextField(
                controller: _countCtrl,
                enabled: !_running,
                decoration: const InputDecoration(
                  labelText: 'Count',
                  isDense: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _payloadCtrl,
            enabled: !_running,
            decoration: const InputDecoration(
              labelText: 'Payload (hex)',
              isDense: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: const Icon(Icons.send_outlined),
                  label: Text(_running ? 'SENDING…' : 'SEND PACKETS'),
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
                    _sent.isEmpty ? null : ExportFormatters.txt(_sent),
                toJson: () =>
                    _sent.isEmpty ? null : ExportFormatters.json(_sent),
                toCsv: () => _sent.isEmpty ? null : ExportFormatters.csv(_sent),
                toText: () =>
                    _sent.isEmpty ? null : ExportFormatters.txt(_sent),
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
                    emptyMessage: 'No output yet. Tap SEND PACKETS.',
                    lines: _sent
                        .map((p) => ConsoleFormatters.forge(p, widget.target))
                        .toList(),
                  )
                : StreamLogView(
                    scanning: _running,
                    scrollController: _scroll,
                    emptyMessage: 'Craft and send raw TCP/UDP packets',
                    entries: _sent
                        .map(
                          (p) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 44,
                                  child: Text(
                                    '#${p.index}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                                SizedBox(
                                  width: 60,
                                  child: Text(
                                    p.protocol.toUpperCase(),
                                    style: TextStyle(
                                      color: c.primary,
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 70,
                                  child: Text(
                                    '→${p.dstPort}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                                Icon(
                                  p.sent ? Icons.check : Icons.cancel,
                                  size: 14,
                                  color: Colors.greenAccent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    p.response ?? '',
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
