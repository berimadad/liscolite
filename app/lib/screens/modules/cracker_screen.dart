import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../models/crack_attempt.dart';
import '../../services/api_client.dart';
import '../../services/settings_service.dart';
import '../../services/console_formatters.dart';
import '../../services/export_formatters.dart';
import '../../widgets/stream_log_view.dart';
import '../../widgets/responsive_row.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class CrackerScreen extends StatefulWidget {
  final String target;
  const CrackerScreen({super.key, required this.target});

  @override
  State<CrackerScreen> createState() => _CrackerScreenState();
}

class _CrackerScreenState extends State<CrackerScreen> {
  final List<CrackAttempt> _attempts = [];
  final ScrollController _scroll = ScrollController();
  final ScrollController _consoleScroll = ScrollController();

  late final TextEditingController _targetCtrl;
  final _portCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _userFieldCtrl = TextEditingController(text: 'username');
  final _passFieldCtrl = TextEditingController(text: 'password');
  final _successValueCtrl = TextEditingController();

  StreamSubscription? _sub;
  StreamSubscription? _checkSub;
  WebSocketChannel? _ws;

  bool _running = false;
  bool _checking = false;
  String? _portStatus;
  String? _portMessage;
  String _service = 'ssh';
  String _successType = 'contains'; // contains | status | redirect
  ViewStyle _style = ViewStyle.normal;

  @override
  void initState() {
    super.initState();
    _targetCtrl = TextEditingController(text: widget.target);
    _portCtrl.text = _defaultPort(_service).toString();
  }

  int _defaultPort(String service) {
    switch (service) {
      case 'ssh':
        return 22;
      case 'ftp':
        return 21;
      case 'smb':
        return 445;
      case 'rdp':
        return 3389;
      case 'http':
        return 80;
      default:
        return 22;
    }
  }

  Future<ApiClient> _client() async {
    final svc = SettingsService();
    final host = await svc.getHost();
    final token = await svc.getToken();
    return ApiClient(host: host, token: token);
  }

  Future<void> _checkPort() async {
    setState(() {
      _checking = true;
      _portStatus = null;
      _portMessage = null;
    });
    final target = _targetCtrl.text.trim();
    final port = int.tryParse(_portCtrl.text) ?? _defaultPort(_service);
    final client = await _client();
    _checkSub?.cancel();
    final ws = client.openWs('/ws/crack/check', {
      'target': target,
      'port': port.toString(),
    });
    _checkSub = ws.stream.listen(
      (event) {
        final msg = jsonDecode(event as String) as Map<String, dynamic>;
        final type = msg['type'] as String?;
        if (type == 'result') {
          setState(() {
            _checking = false;
            _portStatus = (msg['open'] == true) ? 'open' : 'closed';
            _portMessage = msg['error'] as String?;
          });
        } else if (type == 'error') {
          setState(() {
            _checking = false;
            _portStatus = 'error';
            _portMessage = msg['message'] as String?;
          });
        }
      },
      onDone: () {
        if (mounted && _checking) setState(() => _checking = false);
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _checking = false;
            _portStatus = 'error';
            _portMessage = 'Connection failed';
          });
        }
      },
    );
  }

  Future<void> _run() async {
    final target = _targetCtrl.text.trim();
    final port = int.tryParse(_portCtrl.text);
    if (target.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Target is empty')));
      return;
    }
    if (port == null || port < 1 || port > 65535) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid port (1–65535)')));
      return;
    }

    setState(() {
      _attempts.clear();
      _running = true;
      _portStatus = null;
      _portMessage = null;
    });
    _sub?.cancel();

    final client = await _client();
    final params = <String, String>{
      'target': target,
      'service': _service,
      'port': port.toString(),
    };

    if (_service == 'http') {
      if (_urlCtrl.text.trim().isNotEmpty) {
        params['url'] = _urlCtrl.text.trim();
      }
      final tmpl = {
        'user_field': _userFieldCtrl.text.trim().isEmpty
            ? 'username'
            : _userFieldCtrl.text.trim(),
        'pass_field': _passFieldCtrl.text.trim().isEmpty
            ? 'password'
            : _passFieldCtrl.text.trim(),
        'success_type': _successType,
        'success_value': _successValueCtrl.text.trim(),
      };
      params['template'] = jsonEncode(tmpl);
    }

    _ws = client.openWs('/ws/crack', params);

    _sub = _ws!.stream.listen(
      (event) {
        final msg = jsonDecode(event as String) as Map<String, dynamic>;
        final type = msg['type'] as String?;
        if (type == 'port_open') {
          setState(() {
            _portStatus = 'open';
            _portMessage = null;
          });
        } else if (type == 'attempt') {
          final a = CrackAttempt.fromJson(
            msg['attempt'] as Map<String, dynamic>,
          );
          setState(() => _attempts.add(a));
          _autoScroll();
        } else if (type == 'done') {
          setState(() => _running = false);
          if (msg['found'] == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Credentials found!'),
                backgroundColor: Colors.greenAccent,
              ),
            );
          }
        } else if (type == 'error') {
          setState(() {
            _running = false;
            _portStatus = 'closed';
            _portMessage = msg['message'] as String?;
          });
        }
      },
      onDone: () {
        if (mounted) setState(() => _running = false);
      },
      onError: (_) {
        if (mounted) setState(() => _running = false);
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
    _sub?.cancel();
    _ws?.sink.close();
    _ws = null;
    setState(() => _running = false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _checkSub?.cancel();
    _ws?.sink.close();
    _scroll.dispose();
    _consoleScroll.dispose();
    _targetCtrl.dispose();
    _portCtrl.dispose();
    _urlCtrl.dispose();
    _userFieldCtrl.dispose();
    _passFieldCtrl.dispose();
    _successValueCtrl.dispose();
    super.dispose();
  }

  String _baseName() =>
      'crack_${_targetCtrl.text.replaceAll('.', '-')}_$_service';

  Widget _statusBanner(ColorScheme c) {
    if (_checking) {
      return Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: c.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: c.primary.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Checking service…',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }
    if (_portStatus == null) return const SizedBox.shrink();
    final isOpen = _portStatus == 'open';
    final isError = _portStatus == 'error';
    final color = isOpen
        ? Colors.greenAccent
        : (isError ? Colors.orangeAccent : Colors.redAccent);
    final icon = isOpen
        ? Icons.check_circle
        : (isError ? Icons.help_outline : Icons.cancel);
    final label = isOpen
        ? 'Port ${_portCtrl.text} ($_service.toUpperCase()) is OPEN'
        : (isError
              ? 'Check failed: ${_portMessage ?? "unknown"}'
              : 'Port ${_portCtrl.text} ($_service.toUpperCase()) is NOT open — ${_portMessage ?? "refused"}');
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _httpTemplatePanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.blueAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 14,
                color: Colors.blueAccent,
              ),
              const SizedBox(width: 6),
              Text(
                'HTTP template — required for reliable results',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blueAccent.shade100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _urlCtrl,
            enabled: !_running,
            decoration: const InputDecoration(
              labelText: 'Login URL',
              isDense: true,
              prefixIcon: Icon(Icons.link, size: 18),
              helperText: 'e.g. http://127.0.0.1:5000/login',
            ),
          ),
          const SizedBox(height: 8),
          ResponsiveRow(
            children: [
              TextField(
                controller: _userFieldCtrl,
                enabled: !_running,
                decoration: const InputDecoration(
                  labelText: 'Username field',
                  isDense: true,
                  helperText: 'HTML name= attribute',
                ),
              ),
              TextField(
                controller: _passFieldCtrl,
                enabled: !_running,
                decoration: const InputDecoration(
                  labelText: 'Password field',
                  isDense: true,
                  helperText: 'HTML name= attribute',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'DETECT SUCCESS BY',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          RadioListTile<String>(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Response contains',
              style: TextStyle(fontSize: 12),
            ),
            value: 'contains',
            groupValue: _successType,
            onChanged: _running
                ? null
                : (v) => setState(() => _successType = v!),
          ),
          RadioListTile<String>(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Response status is',
              style: TextStyle(fontSize: 12),
            ),
            value: 'status',
            groupValue: _successType,
            onChanged: _running
                ? null
                : (v) => setState(() => _successType = v!),
          ),
          RadioListTile<String>(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Redirects to', style: TextStyle(fontSize: 12)),
            value: 'redirect',
            groupValue: _successType,
            onChanged: _running
                ? null
                : (v) => setState(() => _successType = v!),
          ),
          TextField(
            controller: _successValueCtrl,
            enabled: !_running,
            decoration: InputDecoration(
              labelText: switch (_successType) {
                'contains' => 'Text that appears only on success',
                'status' => 'HTTP status code (e.g. 302)',
                'redirect' => 'URL path (e.g. /dashboard)',
                _ => 'Value',
              },
              isDense: true,
              helperText: switch (_successType) {
                'contains' => 'Example: "Welcome" or "dashboard" or "logout"',
                'status' => 'Example: 302',
                'redirect' => 'Example: /dashboard or /home',
                _ => '',
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Legal warning
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Authorized targets only. Unauthorized access is illegal.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.redAccent.shade100,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Target + Service + Port
            ResponsiveRow(
              children: [
                TextField(
                  controller: _targetCtrl,
                  enabled: !_running,
                  decoration: const InputDecoration(
                    labelText: 'Target',
                    isDense: true,
                    prefixIcon: Icon(Icons.dns_outlined, size: 18),
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _service,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'ssh', child: Text('SSH')),
                    DropdownMenuItem(value: 'ftp', child: Text('FTP')),
                    DropdownMenuItem(value: 'smb', child: Text('SMB')),
                    DropdownMenuItem(value: 'rdp', child: Text('RDP')),
                    DropdownMenuItem(value: 'http', child: Text('HTTP-Form')),
                  ],
                  onChanged: _running
                      ? null
                      : (v) {
                          if (v == null) return;
                          setState(() {
                            _service = v;
                            _portCtrl.text = _defaultPort(v).toString();
                            _portStatus = null;
                            _portMessage = null;
                          });
                        },
                  decoration: const InputDecoration(
                    labelText: 'Service',
                    isDense: true,
                  ),
                ),
                TextField(
                  controller: _portCtrl,
                  enabled: !_running,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Port',
                    isDense: true,
                  ),
                ),
              ],
            ),

            // HTTP template panel (only for http)
            if (_service == 'http') _httpTemplatePanel(),

            const SizedBox(height: 12),

            // Action buttons
            ResponsiveRow(
              breakpoint: 500,
              children: [
                OutlinedButton.icon(
                  onPressed: (_running || _checking) ? null : _checkPort,
                  icon: const Icon(Icons.wifi_find, size: 18),
                  label: const Text('CHECK SERVICE'),
                ),
                FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: const Icon(Icons.lock_open),
                  label: Text(_running ? 'CRACKING…' : 'START CRACK'),
                ),
                OutlinedButton(
                  onPressed: _running ? _stop : null,
                  child: const Text('STOP'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            _statusBanner(c),

            // Export + view toggle
            Row(
              children: [
                ExportActions(
                  baseName: _baseName(),
                  toCopy: () => _attempts.isEmpty
                      ? null
                      : ExportFormatters.txt(_attempts),
                  toJson: () => _attempts.isEmpty
                      ? null
                      : ExportFormatters.json(_attempts),
                  toCsv: () => _attempts.isEmpty
                      ? null
                      : ExportFormatters.csv(_attempts),
                  toText: () => _attempts.isEmpty
                      ? null
                      : ExportFormatters.txt(_attempts),
                ),
                const Spacer(),
                ViewStyleToggle(
                  current: _style,
                  onChanged: (s) => setState(() => _style = s),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Log area — fixed height since parent is scrollable
            SizedBox(
              height: 360,
              child: _style == ViewStyle.console
                  ? ConsoleView(
                      scrollController: _consoleScroll,
                      scanning: _running,
                      emptyMessage:
                          'No output yet. Configure template, then start.',
                      lines: _attempts
                          .map(
                            (a) => ConsoleFormatters.crack(a, _targetCtrl.text),
                          )
                          .toList(),
                    )
                  : StreamLogView(
                      scanning: _running,
                      scrollController: _scroll,
                      emptyMessage:
                          'Pick a service, verify the port, then start cracking.',
                      entries: _attempts
                          .map(
                            (a) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 40,
                                    child: Text(
                                      '#${a.attempt}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 100,
                                    child: Text(
                                      a.username,
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        color: c.onSurface,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      a.password,
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        color: c.onSurface.withOpacity(0.6),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    a.success
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    size: 16,
                                    color: a.success
                                        ? Colors.greenAccent
                                        : c.onSurface.withOpacity(0.2),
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
      ),
    );
  }
}
