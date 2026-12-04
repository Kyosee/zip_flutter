import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zip_flutter/src/generated_bindings.dart';
import 'package:zip_flutter/zip_flutter.dart';

void main() {
  test('ssize_t matches the native pointer width', () {
    expect(ffi.sizeOf<ssize_t>(), ffi.sizeOf<ffi.IntPtr>());
  });

  test('native ZIP count, entry index and reads round trip', () {
    final directory = Directory.systemTemp.createTempSync('zip-abi-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final path = '${directory.path}/fixture.zip';
    final bytes = Uint8List.fromList(utf8.encode('ZIP ABI fixture'));
    final writer = ZipFile.open(path);
    try {
      writer.addFileFromBytes('folder/漫画.txt', bytes);
      writer.addFileFromBytes('second.txt', bytes);
    } finally {
      writer.close();
    }
    final reader = ZipFile.openRead(path);
    try {
      expect(reader.entriesCount, 2);
      final entry = reader.getEntryByName('second.txt');
      expect(entry.index, 1);
      expect(entry.read(), bytes);
      final first = reader.getEntryByIndex(0);
      expect(first.name, 'folder/漫画.txt');
      expect(first.read(), bytes);
      final extracted = File('${directory.path}/extracted.txt');
      first.writeToFile(extracted.path);
      expect(extracted.readAsBytesSync(), bytes);
    } finally {
      reader.close();
    }
  });
}
