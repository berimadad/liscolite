import 'package:flutter/material.dart';
import '../models/device.dart';
import '../services/mock_service.dart';
import '../widgets/device_tile.dart';
import 'device_detail_screen.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  List<Device> _devices = [];
  bool _scanning = false;
  bool _scanned = false;

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _devices = [];
      _scanned = false;
    });
    final found = await MockService.scanNetwork();
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _scanned = true;
      _devices = found;
    });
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
            FilledButton.icon(
              onPressed: _scanning ? null : _scan,
              icon: Icon(_scanning ? Icons.hourglass_top : Icons.radar),
              label: Text(_scanning ? 'SCANNING…' : 'SCAN NETWORK'),
            ),
            const SizedBox(height: 20),
            if (_scanning)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: c.primary),
                      const SizedBox(height: 20),
                      Text(
                        'Probing LAN…',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              )
            else if (!_scanned)
              Expanded(
                child: Center(
                  child: Text(
                    'Tap SCAN NETWORK to discover devices on your LAN',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else if (_devices.isEmpty)
              const Expanded(child: Center(child: Text('No devices found.')))
            else
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${_devices.length} DEVICES FOUND',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _devices.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final d = _devices[i];
                          return DeviceTile(
                            device: d,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => DeviceDetailScreen(device: d),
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
