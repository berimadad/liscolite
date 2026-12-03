import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liscolite/screens/discovery_screen.dart';
import '../providers/app_providers.dart';
import '../widgets/module_card.dart';
import '../widgets/status_dot.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionProvider);
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ───────────────────────────────────────────────
              Row(
                children: [
                  Icon(Icons.shield_moon_outlined, color: c.primary, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    'LISCOLITE',
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(fontSize: 28),
                  ),
                  const Spacer(),
                  connection.when(
                    data: (_) =>
                        const StatusDot(connected: true, label: 'Connected'),
                    loading: () =>
                        const StatusDot(connected: false, label: 'Testing…'),
                    error: (_, __) =>
                        const StatusDot(connected: false, label: 'Offline'),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'RECON · MITM · FORGE',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(letterSpacing: 3),
              ),
                            const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DiscoveryScreen()),
                ),
                icon: const Icon(Icons.radar),
                label: const Text('DISCOVER NETWORK'),
              ),
              const SizedBox(height: 24),
              Text('MODULES', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),

              // ── Module grid ──────────────────────────────────────────
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth > 900 ? 3 : 2;
                    final cardWidth =
                        (constraints.maxWidth - 12 * (cols - 1)) / cols;
                    final cardHeight = (cardWidth / 1.2).clamp(120.0, 180.0);

                    return GridView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: cardHeight,
                      ),
                      itemCount: _modules.length,
                      itemBuilder: (context, index) {
                        final m = _modules[index];
                        return ModuleCard(
                          icon: m.icon,
                          title: m.title,
                          subtitle: m.subtitle,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleSpec {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ModuleSpec(this.icon, this.title, this.subtitle);
}

const _modules = <_ModuleSpec>[
  _ModuleSpec(Icons.route, 'TRACE', 'Traceroute to target'),
  _ModuleSpec(Icons.search, 'PORT SCAN', 'SYN port discovery'),
  _ModuleSpec(Icons.memory, 'SERVICES', 'OS + service detection'),
  _ModuleSpec(Icons.bug_report_outlined, 'EXPLOITS', 'Vuln → exploit match'),
  _ModuleSpec(Icons.lock_open, 'CRACKER', 'Multi-proto brute force'),
  _ModuleSpec(Icons.dns_outlined, 'MITM', 'ARP · proxy · inject'),
  _ModuleSpec(Icons.storage, 'SESSIONS', 'Pwned targets'),
  _ModuleSpec(Icons.send_outlined, 'FORGE', 'Custom TCP/UDP packets'),
];
