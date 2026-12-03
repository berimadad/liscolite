import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/service_result.dart';
import '../../services/mock_services.dart';
import '../../widgets/stream_log_view.dart';

class ServiceInspectorScreen extends StatefulWidget {
  final String target;
  const ServiceInspectorScreen({super.key, required this.target});

  @override
  State<ServiceInspectorScreen> createState() => _ServiceInspectorScreenState();
}

class _ServiceInspectorScreenState extends State<ServiceInspectorScreen> {
  final List<ServiceResult> _results = [];
  final ScrollController _scroll = ScrollController();
  StreamSubscription<ServiceResult>? _sub;
  bool _running = false;

  Future<void> _run() async {
    setState(() {
      _results.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockServices.services(widget.target).listen(
      (s) {
        setState(() => _results.add(s));
      },
      onDone: () {
        if (mounted) setState(() => _running = false);
      },
    );
  }

  void _stop() {
    _sub?.cancel();
    setState(() => _running = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _scroll.dispose();
    super.dispose();
  }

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
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: const Icon(Icons.memory),
                  label: Text(_running ? 'INSPECTING…' : 'RUN DEEP SCAN'),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _running ? _stop : null,
                child: const Text('STOP'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamLogView(
              scanning: _running,
              scrollController: _scroll,
              emptyMessage: 'Tap RUN DEEP SCAN for OS + service fingerprinting',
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
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        subtitle: Text(
                          s.version,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        children: [
                          if (s.osGuess != null)
                            ListTile(
                              dense: true,
                              leading: const Icon(Icons.computer, size: 18),
                              title: Text(
                                'OS: ${s.osGuess}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          for (final script in s.scripts)
                            ListTile(
                              dense: true,
                              leading: const Icon(Icons.terminal, size: 18),
                              title: Text(
                                script,
                                style: Theme.of(context).textTheme.bodySmall,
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
