import 'package:flutter/material.dart';
import '../models/device.dart';
import 'modules/trace_screen.dart';
import 'modules/port_scan_screen.dart';
import 'modules/service_inspector_screen.dart';
import 'modules/exploit_finder_screen.dart';
import 'modules/cracker_screen.dart';
import 'modules/mitm_screen.dart';
import 'modules/sessions_screen.dart';
import 'modules/forge_screen.dart';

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
                  TraceScreen(target: device.ip),
                  PortScanScreen(target: device.ip),
                  ServiceInspectorScreen(target: device.ip),
                  ExploitFinderScreen(target: device.ip),
                  CrackerScreen(target: device.ip),
                  MitmScreen(target: device.ip),
                  const SessionsScreen(),
                  ForgeScreen(target: device.ip),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
