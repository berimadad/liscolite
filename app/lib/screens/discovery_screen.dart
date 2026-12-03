import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/device.dart';
import '../providers/app_providers.dart';
import '../services/api_client.dart';
import '../services/console_formatters.dart';
import '../services/export_formatters.dart';
import '../widgets/device_tile.dart';
import '../widgets/export/console_view.dart';
import '../widgets/export/export_actions.dart';
import '../widgets/export/view_style_toggle.dart';
import 'device_detail_screen.dart';

class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  final List<Device> _devices = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();
  bool _scanning = false;
  String? _error;
  WebSocketChannel? _ws;
  StreamSubscription? _wsSub;
  ViewStyle _style = ViewStyle.normal;

  Future<ApiClient> _client() async {
    final svc = ref.read(settingsServiceProvider);
    final host = await svc.getHost();
    final token = await svc.getToken();
    return ApiClient(host: host, token: token);
  }

  Future<void> _scan() async {
    setState(() {
      _devices.clear();
      _error = null;
      _scanning = true;
    });

    final client = await _client();
    _ws = client.openWs('/ws/discovery');
    _wsSub = _ws!.stream.listen(
      (event) {
        final msg = jsonDecode(event as String) as Map<String, dynamic>;
        final type = msg['type'] as String?;
        if (type == 'device') {
          final d = Device.fromJson(msg['device'] as Map<String, dynamic>);
          setState(() => _devices.add(d));
          _autoScroll();
        } else if (type == 'done') {
          setState(() => _scanning = false);
        } else if (type == 'error') {
          setState(() {
            _scanning = false;
            _error = msg['message'] as String? ?? 'Unknown error';
          });
        }
      },
      onDone: () {
        if (mounted) setState(() => _scanning = false);
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _scanning = false;
            _error = 'WebSocket error: $e';
          });
        }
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
    _wsSub?.cancel();
    _ws?.sink.close();
    _ws = null;
    _wsSub = null;
    setState(() => _scanning = false);
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _ws?.sink.close();
    _scroll.dispose();
    _consoleScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('DISCOVERY')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _scanning ? null : _scan,
                    icon: Icon(_scanning ? Icons.hourglass_top : Icons.radar),
                    label: Text(_scanning ? 'SCANNING…' : 'SCAN NETWORK'),
                  ),
                ),
                if (_scanning) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: _stop, child: const Text('STOP')),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // ── Export + View toggle toolbar ────────────────────
            Row(
              children: [
                ExportActions(
                  baseName: 'discovery',
                  toCopy: () =>
                      _devices.isEmpty ? null : ExportFormatters.txt(_devices),
                  toJson: () =>
                      _devices.isEmpty ? null : ExportFormatters.json(_devices),
                  toCsv: () =>
                      _devices.isEmpty ? null : ExportFormatters.csv(_devices),
                  toText: () =>
                      _devices.isEmpty ? null : ExportFormatters.txt(_devices),
                ),
                const Spacer(),
                ViewStyleToggle(
                  current: _style,
                  onChanged: (s) => setState(() => _style = s),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                ),
                child: Text(
                  'Error: $_error',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),

            // ── Body: normal or console ────────────────────────
            Expanded(
              child: _style == ViewStyle.console
                  ? ConsoleView(
                      scrollController: _consoleScroll,
                      scanning: _scanning,
                      emptyMessage: 'No output yet. Tap SCAN NETWORK.',
                      lines: _devices
                          .map((d) => ConsoleFormatters.discovery(d))
                          .toList(),
                    )
                  : _scanning && _devices.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 20),
                          Text('Probing LAN…'),
                        ],
                      ),
                    )
                  : _devices.isEmpty && _error == null
                  ? Center(
                      child: Text(
                        'Tap SCAN NETWORK to discover devices on your LAN',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${_devices.length} DEVICES FOUND',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            controller: _scroll,
                            itemCount: _devices.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final d = _devices[i];
                              return DeviceTile(
                                device: d,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DeviceDetailScreen(device: d),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );

  }
}
