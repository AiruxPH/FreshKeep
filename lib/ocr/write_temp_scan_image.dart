import 'dart:typed_data';

import 'write_temp_scan_image_stub.dart'
    if (dart.library.io) 'write_temp_scan_image_io.dart'
    as impl;

/// Persists cropped PNG bytes to a temporary file path on mobile/desktop so
/// ML Kit can scan the exact cropped region, returning a safe placeholder on web.
Future<String> writeTempScanImage(Uint8List bytes) =>
    impl.writeTempScanImage(bytes);

/// Removes a temporary cropped image file if it exists.
Future<void> deleteTempScanImage(String path) => impl.deleteTempScanImage(path);
