import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/port_result.dart';
import '../../services/mock_port_scan_service.dart';
import '../../widgets/stream_log_view.dart';

class PortScanScreen extends StatefulWidget {
  final String target;
  const PortScanScreen({super.key, required this.target});

  @override
  State<PortScanScreen> createState() => _PortScanScreenState();
}

class _PortScanScreenState extends State<PortScanScreen> {
  final List<PortResult> _ports = [];
  final ScrollController _scroll = ScrollController();
  final _rangeCtrl = TextEditingController(text: '1-1000');
  StreamSubscription<PortResult>? _sub;
  bool _running = false;

  Future<void> _run() async {
    setState(() {
      _ports.clear();
      _running = true;
    });
    _sub?.cancel();
    _sub = MockPortScanService.scan(widget.target, ports: _rangeCtrl.text)
        .listen(
          (p) {
            setState(() => _ports.add(p));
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
    _rangeCtrl.dispose();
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'TARGET  ${widget.target}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              SizedBox(
                width: 140,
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
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _running ? _stop : null,
                child: const Text('STOP'),
              ),
            ],
          ),
          if (_ports.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${_ports.length} OPEN PORTS',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamLogView(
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
                          bottom: BorderSide(color: c.primary.withOpacity(0.1)),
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
                              p.version != null
                                  ? '${p.service} · ${p.version}'
                                  : p.service ?? '',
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
