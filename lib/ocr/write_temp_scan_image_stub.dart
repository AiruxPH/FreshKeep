import 'dart:typed_data';

Future<String> writeTempScanImage(Uint8List bytes) async =>
    'cropped_sample_${bytes.length}.png';

Future<void> deleteTempScanImage(String path) async {}
