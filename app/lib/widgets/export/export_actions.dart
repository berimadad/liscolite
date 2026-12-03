import 'package:flutter/material.dart';
import '../../services/export_service.dart';

/// Renders Copy + Save .json + Save .csv + Save .txt in a compact row.
///
/// Callbacks return the data as the appropriate string.
/// If a callback is null, its button is disabled.
class ExportActions extends StatelessWidget {
  final String baseName; // e.g., "portscan_10.88.202.59"
  final String? Function()? toText; // returns TXT content
  final String? Function()? toJson; // returns JSON content
  final String? Function()? toCsv; // returns CSV content
  final String? Function()?
  toCopy; // returns clipboard text (often same as TXT)

  const ExportActions({
    super.key,
    required this.baseName,
    this.toText,
    this.toJson,
    this.toCsv,
    this.toCopy,
  });

  Future<void> _handleSave(
    BuildContext context,
    String? content,
    String ext,
  ) async {
    if (content == null || content.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nothing to save yet')));
      return;
    }
    await ExportService.saveFile(
      context: context,
      content: content,
      suggestedName: baseName,
      extension: ext,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Copy to clipboard',
          iconSize: 18,
          icon: Icon(Icons.copy, color: c.primary),
          onPressed: toCopy == null
              ? null
              : () async {
                  final txt = toCopy?.call();
                  if (txt == null || txt.isEmpty) return;
                  await ExportService.copy(context, txt);
                },
        ),
        IconButton(
          tooltip: 'Save as .json',
          iconSize: 18,
          icon: Icon(Icons.data_object, color: c.primary),
          onPressed: toJson == null
              ? null
              : () => _handleSave(context, toJson?.call(), 'json'),
        ),
        IconButton(
          tooltip: 'Save as .csv',
          iconSize: 18,
          icon: Icon(Icons.table_chart_outlined, color: c.primary),
          onPressed: toCsv == null
              ? null
              : () => _handleSave(context, toCsv?.call(), 'csv'),
        ),
        IconButton(
          tooltip: 'Save as .txt',
          iconSize: 18,
          icon: Icon(Icons.description_outlined, color: c.primary),
          onPressed: toText == null
              ? null
              : () => _handleSave(context, toText?.call(), 'txt'),
        ),
      ],
    );
  }
}
