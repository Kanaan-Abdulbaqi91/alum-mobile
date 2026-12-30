import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final exportServiceProvider = Provider<ExportService>((ref) => const ExportService());

/// Unified UTF-8 BOM CSV, JSON, and binary PDF export utility matching
/// alum-store web export schemas (Inventory, Lookups, Customers, Suppliers,
/// Sales Orders, Purchase Orders, Dashboard, Users, Roles).
class ExportService {
  const ExportService();

  /// RFC 4180 CSV encoder with UTF-8 BOM so Excel opens Arabic & Hebrew cleanly.
  String buildCsv({
    required List<String> headers,
    required List<List<Object?>> rows,
    bool includeUtf8Bom = true,
  }) {
    final buffer = StringBuffer();
    if (includeUtf8Bom) {
      buffer.write('\uFEFF');
    }
    buffer.writeln(headers.map(_escapeCsvCell).join(','));
    for (final row in rows) {
      buffer.writeln(row.map((c) => _escapeCsvCell(c?.toString() ?? '')).join(','));
    }
    return buffer.toString();
  }

  /// Pretty-printed JSON export (used by Dashboard Data Export).
  String buildPrettyJson(Object data) {
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Writes text content (CSV / JSON) to a temporary file ready for sharing/printing.
  Future<File> writeTextFile({
    required String filename,
    required String content,
    Directory? directory,
  }) async {
    final dir = directory ?? Directory.systemTemp;
    final sanitized = filename.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final file = File('${dir.path}/$sanitized');
    return file.writeAsString(content, encoding: utf8, flush: true);
  }

  /// Writes binary PDF bytes (e.g. from `GET /purchase-orders/:id/pdf`) to a temp file.
  Future<File> writeBinaryFile({
    required String filename,
    required Uint8List bytes,
    Directory? directory,
  }) async {
    final dir = directory ?? Directory.systemTemp;
    final sanitized = filename.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final file = File('${dir.path}/$sanitized');
    return file.writeAsBytes(bytes, flush: true);
  }

  String _escapeCsvCell(String value) {
    final needsQuoting = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuoting) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
