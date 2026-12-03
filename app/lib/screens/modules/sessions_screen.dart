import 'package:flutter/material.dart';
import '../../models/session_record.dart';
import '../../services/mock_services.dart';
import '../../services/export_formatters.dart';
import '../../widgets/export/export_actions.dart';
import '../../widgets/export/view_style_toggle.dart';
import '../../widgets/export/console_view.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  ViewStyle _style = ViewStyle.normal;

  List<SessionRecord> get _sessions => MockServices.sessions();

  List<ConsoleLine> _consoleLines() {
    final rows = _sessions;
    final lines = <ConsoleLine>[];
    final header =
        'ID'.padRight(10) +
        'TARGET'.padRight(18) +
        'STATUS'.padRight(10) +
        'FINDINGS'.padRight(10) +
        'CREDS'.padRight(8) +
        'CREATED';
    lines.add(ConsoleLine(header, color: const Color(0xFF7FD1FF)));
    lines.add(ConsoleLine('-' * 80, color: const Color(0xFF555555)));
    for (final s in rows) {
      final line =
          s.id.substring(0, 8).padRight(10) +
          s.target.padRight(18) +
          s.status.padRight(10) +
          s.findingsCount.toString().padRight(10) +
          s.credentialsCount.toString().padRight(8) +
          '${s.created.hour.toString().padLeft(2, '0')}:${s.created.minute.toString().padLeft(2, '0')}';
      lines.add(
        ConsoleLine(
          line,
          color: s.status == 'active'
              ? const Color(0xFF66FF88)
              : const Color(0xFFAAAAAA),
        ),
      );
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final sessions = _sessions;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '${sessions.length} SESSIONS',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              ExportActions(
                baseName: 'sessions',
                toCopy: () => ExportFormatters.txt(sessions),
                toJson: () => ExportFormatters.json(sessions),
                toCsv: () => ExportFormatters.csv(sessions),
                toText: () => ExportFormatters.txt(sessions),
              ),
              const SizedBox(width: 8),
              ViewStyleToggle(
                current: _style,
                onChanged: (s) => setState(() => _style = s),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _style == ViewStyle.console
                ? ConsoleView(
                    scanning: false,
                    emptyMessage: 'No sessions',
                    lines: _consoleLines(),
                  )
                : ListView.separated(
                    itemCount: sessions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final s = sessions[i];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.hub_outlined, color: c.primary),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        s.target,
                                        style: TextStyle(
                                          color: c.primary,
                                          fontFamily: 'monospace',
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: s.status == 'active'
                                              ? Colors.greenAccent.withOpacity(
                                                  0.2,
                                                )
                                              : c.onSurface.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                        child: Text(
                                          s.status,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: s.status == 'active'
                                                ? Colors.greenAccent
                                                : c.onSurface.withOpacity(0.6),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${s.created.hour.toString().padLeft(2, '0')}:'
                                    '${s.created.minute.toString().padLeft(2, '0')} · '
                                    '${s.findingsCount} findings · ${s.credentialsCount} creds',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
