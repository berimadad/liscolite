import 'package:flutter/material.dart';

class StreamLogView extends StatelessWidget {
  final List<Widget> entries;
  final bool scanning;
  final String emptyMessage;
  final ScrollController? scrollController;

  const StreamLogView({
    super.key,
    required this.entries,
    required this.scanning,
    this.emptyMessage = 'No results yet',
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    if (entries.isEmpty && !scanning) {
      return Center(
        child: Text(
          emptyMessage,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: c.surface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.primary.withOpacity(0.15)),
      ),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(12),
        children: [
          ...entries,
          if (scanning)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                    'scanning…',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
