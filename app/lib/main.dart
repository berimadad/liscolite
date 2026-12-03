import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const LiscoliteApp());

class LiscoliteApp extends StatelessWidget {
  const LiscoliteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liscolite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00FFC8), // neon cyan
          brightness: Brightness.dark,
        ),
        fontFamily: 'Consolas',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _hostCtrl = TextEditingController(text: '127.0.0.1:8765');
  final _tokenCtrl = TextEditingController();
  String _status = 'Not tested';
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hostCtrl.text = prefs.getString('host') ?? '127.0.0.1:8765';
      _tokenCtrl.text = prefs.getString('token') ?? '';
    });
  }

  Future<void> _saveAndTest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('host', _hostCtrl.text);
    await prefs.setString('token', _tokenCtrl.text);

    setState(() {
      _status = 'Testing...';
      _connected = false;
    });

    try {
      final dio = Dio(BaseOptions(
        baseUrl: 'http://${_hostCtrl.text}',
        headers: {'Authorization': 'Bearer ${_tokenCtrl.text}'},
      ));
      final res = await dio.get('/health');
      setState(() {
        _connected = true;
        _status = 'Connected • core v${res.data['data']['version']}';
      });
    } on DioException catch (e) {
      setState(() {
        _connected = false;
        _status = 'Failed: ${e.response?.statusCode ?? e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'LISCOLITE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: c.primary,
                    letterSpacing: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'RECON · MITM · FORGE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.primary.withOpacity(0.6),
                    letterSpacing: 3,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _hostCtrl,
                  style: TextStyle(color: c.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Core host:port',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.dns_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _tokenCtrl,
                  obscureText: true,
                  style: TextStyle(color: c.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Token',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.vpn_key_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saveAndTest,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('SAVE & TEST CONNECTION'),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 12,
                      color: _connected ? Colors.greenAccent : Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _status,
                        style: TextStyle(
                          color: c.onSurface.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}