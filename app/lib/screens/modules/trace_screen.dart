import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/trace_hop.dart';
import '../../services/mock_trace_service.dart';
import '../../widgets/stream_log_view.dart';

class TraceScreen extends StatefulWidget {
  final String target;
  const TraceScreen({super.key, required this.target});

  @override
  State<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends State<TraceScreen> {
  final List<TraceHop> _hops = [];
  final ScrollController _scroll = ScrollController();
  StreamSubscription<TraceHop>? _sub;
  bool _running = false;

  Future<void> _run() async {
    setState(() {
      _hops.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockTraceService.trace(widget.target).listen(
      (hop) {
        setState(() => _hops.add(hop));
        _autoScroll();
      },
      onDone: () {
        if (mounted) setState(() => _running = false);
      },
    );
  }

  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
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
                  icon: const Icon(Icons.route),
                  label: Text(_running ? 'TRACING…' : 'START TRACE'),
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
              emptyMessage:
                  'Tap START TRACE to trace route to ${widget.target}',
              entries: _hops
                  .map(
                    (h) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              '${h.hop}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          SizedBox(
                            width: 140,
                            child: Text(
                              h.ip,
                              style: TextStyle(
                                color: c.primary,
                                fontFamily: 'monospace',
                                fontSize: 13,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              '${h.rttMs.toStringAsFixed(1)} ms',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              h.hostname ?? '—',
                              style: Theme.of(context).textTheme.bodySmall,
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
