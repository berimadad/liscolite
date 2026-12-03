import 'package:flutter/material.dart';

class ConsoleLine {
  final String text;
  final Color? color;
  const ConsoleLine(this.text, {this.color});
}

class ConsoleView extends StatelessWidget {
  final List<ConsoleLine> lines;
  final bool scanning;
  final ScrollController? scrollController;
  final String emptyMessage;

  const ConsoleView({
    super.key,
    required this.lines,
    required this.scanning,
    this.scrollController,
    this.emptyMessage = 'No output yet',
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    if (lines.isEmpty && !scanning) {
      return Center(
        child: Text(emptyMessage, style: Theme.of(context).textTheme.bodySmall),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: const Color(
          0xFF0A0A0A,
        ), // dark even in light mode — terminal feel
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.primary.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(10),
      child: ListView(
        controller: scrollController,
        children: [
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: SelectableText(
                l.text,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                  color: l.color ?? const Color(0xFFE0E0E0),
                ),
              ),
            ),
          if (scanning)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'running…',
                    style: TextStyle(
                      color: c.primary,
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
