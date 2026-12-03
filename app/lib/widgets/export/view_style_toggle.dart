import 'package:flutter/material.dart';

enum ViewStyle { normal, console }

class ViewStyleToggle extends StatelessWidget {
  final ViewStyle current;
  final ValueChanged<ViewStyle> onChanged;

  const ViewStyleToggle({
    super.key,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return SegmentedButton<ViewStyle>(
      segments: [
        ButtonSegment(
          value: ViewStyle.normal,
          icon: Icon(Icons.view_agenda_outlined, size: 14),
          label: const Text('Normal', style: TextStyle(fontSize: 11)),
        ),
        ButtonSegment(
          value: ViewStyle.console,
          icon: Icon(Icons.terminal, size: 14),
          label: const Text('Console', style: TextStyle(fontSize: 11)),
        ),
      ],
      selected: {current},
      onSelectionChanged: (s) => onChanged(s.first),
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        side: WidgetStateProperty.all(
          BorderSide(color: c.primary.withOpacity(0.3)),
        ),
      ),
    );
  }
}
