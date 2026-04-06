import 'dart:typed_data';

Future<Uint8List> readFileAsBytes(String path) async {
  // On web, path should be a blob URL, we should fetch it via http but 
  // this function will not be called in that case anyway based on kIsWeb check.
  throw UnsupportedError('Reading from local filesystem is not supported on Web');
}
