import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/mitm_flow.dart';
import '../../services/mock_services.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/responsive_row.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class MitmScreen extends StatefulWidget {
  final String target;
  const MitmScreen({super.key, required this.target});

  @override
  State<MitmScreen> createState() => _MitmScreenState();
}

class _MitmScreenState extends State<MitmScreen> {
  static const _addons = [
    ('dns_spoof', 'DNS Spoofing', Icons.dns_outlined),
    ('redirect', 'Redirect HTTP', Icons.alt_route),
    ('replace_images', 'Replace Images', Icons.image_outlined),
    ('replace_media', 'Replace Audio/Video', Icons.movie_outlined),
    ('inject', 'Script Injection', Icons.code),
    ('killer', 'Kill Connections', Icons.block),
    ('sniffer', 'Password Sniffer', Icons.vpn_key_outlined),
  ];

  final Set<String> _enabled = {};
  final List<MitmFlow> _flows = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  StreamSubscription<MitmFlow>? _sub;
  bool _running = false;
  bool _https = true;
  ViewStyle _style = ViewStyle.normal;

  Future<void> _run() async {
    if (_enabled.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enable at least one addon')),
      );
      return;
    }
    setState(() {
      _flows.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockServices.mitm(widget.target, _enabled, _https).listen((f) {
      setState(() => _flows.add(f));
      _autoScroll();
    });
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

  Color _kindColor(MitmFlowKind k, Color primary) {
    switch (k) {
      case MitmFlowKind.credential:
        return Colors.orangeAccent;
      case MitmFlowKind.injected:
        return Colors.purpleAccent;
      case MitmFlowKind.dnsSpoof:
        return Colors.yellowAccent;
      case MitmFlowKind.dropped:
        return Colors.redAccent;
      case MitmFlowKind.request:
        return primary;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    _consoleScroll.dispose();
    super.dispose();
  }

  String _baseName() => 'mitm_${widget.target.replaceAll('.', '-')}';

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
          Text('ADDONS', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _addons.map((a) {
              final on = _enabled.contains(a.$1);
              return FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      a.$3,
                      size: 14,
                      color: on ? c.primary : c.onSurface.withOpacity(0.4),
                    ),
                    const SizedBox(width: 6),
                    Text(a.$2, style: const TextStyle(fontSize: 11)),
                  ],
                ),
                selected: on,
                onSelected: _running
                    ? null
                    : (v) {
                        setState(() {
                          if (v) {
                            _enabled.add(a.$1);
                          } else {
                            _enabled.remove(a.$1);
                          }
                        });
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          ResponsiveRow(
            breakpoint: 600,
            children: [
              Row(
                children: [
                  Switch(
                    value: _https,
                    onChanged: _running
                        ? null
                        : (v) => setState(() => _https = v),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'HTTPS interception (CA required)',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('CA Certificate'),
                      content: const Text(
                        'In a real deployment this opens the CA cert install flow.\n\n'
                        'For now this is a mock — the CA cert URL would be shown here, '
                        'along with a QR code the target device scans to install it.\n\n'
                        'Without trusting the CA, HTTPS sites show a certificate warning.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('CLOSE'),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.security, size: 16),
                label: const Text('INSTALL CA'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _running ? _stop : _run,
            icon: Icon(_running ? Icons.stop : Icons.play_arrow),
            label: Text(_running ? 'STOP MITM' : 'START MITM'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ExportActions(
                baseName: _baseName(),
                toCopy: () =>
                    _flows.isEmpty ? null : ExportFormatters.txt(_flows),
                toJson: () =>
                    _flows.isEmpty ? null : ExportFormatters.json(_flows),
                toCsv: () =>
                    _flows.isEmpty ? null : ExportFormatters.csv(_flows),
                toText: () =>
                    _flows.isEmpty ? null : ExportFormatters.txt(_flows),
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
                    emptyMessage:
                        'No output yet. Enable addons, then START MITM.',
                    lines: _flows
                        .map((f) => ConsoleFormatters.mitm(f))
                        .toList(),
                  )
                : StreamLogView(
                    scanning: _running,
                    scrollController: _scroll,
                    emptyMessage:
                        'Enable addons, then START MITM. Traffic events will stream here.',
                    entries: _flows
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 60,
                                  child: Text(
                                    '${f.time.hour.toString().padLeft(2, '0')}:'
                                    '${f.time.minute.toString().padLeft(2, '0')}:'
                                    '${f.time.second.toString().padLeft(2, '0')}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(
                                    top: 4,
                                    right: 8,
                                  ),
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _kindColor(f.kind, c.primary),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    f.summary,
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
