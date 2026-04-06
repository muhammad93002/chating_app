import 'dart:io' as io;
import 'dart:typed_data';

Future<Uint8List> readFileAsBytes(String path) async {
  return await io.File(path).readAsBytes();
}
