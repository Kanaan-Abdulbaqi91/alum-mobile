import 'dart:io';
import 'dart:typed_data';
import 'package:albar_mobile/core/services/export_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = ExportService();

  group('ExportService', () {
    test('builds RFC 4180 CSV with UTF-8 BOM and proper escaping', () {
      final csv = service.buildCsv(
        headers: ['ID', 'Name', 'Notes'],
        rows: [
          ['1', 'Klil 7000, "Heavy"', 'Line 1\nLine 2'],
          ['2', 'ألمنيوم 6063', null],
        ],
      );

      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(csv, contains('ID,Name,Notes'));
      expect(csv, contains('1,"Klil 7000, ""Heavy""","Line 1\nLine 2"'));
      expect(csv, contains('2,ألمنيوم 6063,'));
    });

    test('writes text and binary files cleanly to temp directory', () async {
      final dir = await Directory.systemTemp.createTemp('albar_export_test_');
      try {
        final jsonFile = await service.writeTextFile(
          filename: 'dashboard export.json',
          content: service.buildPrettyJson({'totalStock': 420}),
          directory: dir,
        );
        expect(await jsonFile.exists(), isTrue);
        expect(await jsonFile.readAsString(), contains('"totalStock": 420'));

        final pdfFile = await service.writeBinaryFile(
          filename: 'PO-2026-0001.pdf',
          bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
          directory: dir,
        );
        expect(await pdfFile.exists(), isTrue);
        expect(await pdfFile.readAsBytes(), [0x25, 0x50, 0x44, 0x46]);
      } finally {
        await dir.delete(recursive: true);
      }
    });
  });
}
