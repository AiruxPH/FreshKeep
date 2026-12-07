import 'dart:io';
import 'dart:typed_data';

Future<String> writeTempScanImage(Uint8List bytes) async {
  final file = File(
    '${Directory.systemTemp.path}/freshkeep_crop_${DateTime.now().microsecondsSinceEpoch}.png',
  );
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

Future<void> deleteTempScanImage(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {}
}
