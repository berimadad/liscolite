import 'package:flutter/material.dart';
import '../models/device.dart';

class DeviceDetailScreen extends StatelessWidget {
  final Device device;
  const DeviceDetailScreen({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 8,
      child: Scaffold(
        appBar: AppBar(
          title: Text(device.ip),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: c.primary,
            labelColor: c.primary,
            unselectedLabelColor: c.onSurface.withOpacity(0.5),
            tabs: const [
              Tab(text: 'TRACE'),
              Tab(text: 'SCAN'),
              Tab(text: 'SERVICES'),
              Tab(text: 'EXPLOITS'),
              Tab(text: 'CRACK'),
              Tab(text: 'MITM'),
              Tab(text: 'SESSIONS'),
              Tab(text: 'FORGE'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Device header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.hostname,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    device.mac,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '${device.vendor} · ${device.osGuess}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final label in const [
                    'TRACE',
                    'PORT SCAN',
                    'SERVICE INSPECTOR',
                    'EXPLOIT FINDER',
                    'LOGIN CRACKER',
                    'MITM',
                    'SESSIONS',
                    'PACKET FORGER',
                  ])
                    _PlaceholderTab(label: label, target: device.ip),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String label;
  final String target;
  const _PlaceholderTab({required this.label, required this.target});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 48, color: c.primary.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text(label, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Coming in next sub-step · target $target',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
