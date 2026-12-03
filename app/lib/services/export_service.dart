import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportService {
  /// Copies [text] to system clipboard, shows a snackbar.
  static Future<void> copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  /// Saves [content] to a user-chosen location. On desktop: native Save-As.
  /// On mobile: writes to temp, opens share sheet.
  /// Returns the saved path, or null if canceled.
  static Future<String?> saveFile({
    required BuildContext context,
    required String content,
    required String suggestedName,
    required String extension, // "json" / "csv" / "txt"
  }) async {
    final fileName = '$suggestedName.$extension';

    if (Platform.isAndroid || Platform.isIOS) {
      // Mobile: write to temp, then share
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(content);
      await Share.shareXFiles([
        XFile(file.path),
      ], subject: 'Liscolite export — $suggestedName');
      return file.path;
    }

    // Desktop: native save dialog
    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [
        XTypeGroup(label: extension.toUpperCase(), extensions: [extension]),
      ],
    );
    if (location == null) return null;
    final file = File(location.path);
    await file.writeAsString(content);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved to ${location.path}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    return location.path;
  }

  /// Convert a list of maps to CSV.
  static String toCsv(
    List<Map<String, dynamic>> rows, {
    List<String>? columns,
  }) {
    if (rows.isEmpty) return '';
    final cols = columns ?? rows.first.keys.toList();
    final buffer = StringBuffer();
    buffer.writeln(cols.join(','));
    for (final row in rows) {
      buffer.writeln(
        cols.map((c) => _csvEscape(row[c]?.toString() ?? '')).join(','),
      );
    }
    return buffer.toString();
  }

  static String _csvEscape(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }

  /// Convert to pretty JSON.
  static String toJson(List<Map<String, dynamic>> rows) {
    return const JsonEncoder.withIndent('  ').convert(rows);
  }
}
