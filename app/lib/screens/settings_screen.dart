import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../services/settings_service.dart';
import '../theme/liscolite_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _hostCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  String _status = 'Not tested';
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final svc = ref.read(settingsServiceProvider);
    final host = await svc.getHost();
    final token = await svc.getToken();
    setState(() {
      _hostCtrl.text = host;
      _tokenCtrl.text = token;
    });
  }

  Future<void> _saveAndTest() async {
    final svc = ref.read(settingsServiceProvider);
    await svc.saveConnection(_hostCtrl.text, _tokenCtrl.text);
    ref.invalidate(connectionProvider);

    setState(() {
      _status = 'Testing…';
      _connected = false;
    });
    try {
      await ref.read(connectionProvider.future);
      setState(() {
        _connected = true;
        _status = 'Connected';
      });
    } catch (e) {
      setState(() {
        _connected = false;
        _status = 'Failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final mode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'CORE CONNECTION',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hostCtrl,
              decoration: const InputDecoration(labelText: 'Host:port'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Token'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saveAndTest,
              child: const Text('SAVE & TEST'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 10,
                  color: _connected ? Colors.greenAccent : Colors.redAccent,
                ),
                const SizedBox(width: 8),
                Text(_status, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Text('APPEARANCE', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: mode == ThemeMode.dark,
              onChanged: (v) => ref.read(themeModeProvider.notifier).state = v
                  ? ThemeMode.dark
                  : ThemeMode.light,
            ),
            const SizedBox(height: 16),
            Text('ACCENT', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                _accentChip(
                  LiscoliteAccent.cyan,
                  const Color(0xFF00FFC8),
                  accent,
                ),
                _accentChip(
                  LiscoliteAccent.green,
                  const Color(0xFF39FF14),
                  accent,
                ),
                _accentChip(
                  LiscoliteAccent.orange,
                  const Color(0xFFFF6B00),
                  accent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _accentChip(LiscoliteAccent a, Color color, LiscoliteAccent current) {
    final selected = a == current;
    return GestureDetector(
      onTap: () => ref.read(accentColorProvider.notifier).state = a,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 3,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 12)]
              : [],
        ),
        child: Center(child: Icon(Icons.circle, color: color, size: 24)),
      ),
    );
  }
}
