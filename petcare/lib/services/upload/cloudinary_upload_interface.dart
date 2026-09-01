import 'dart:typed_data';

Future<String> uploadToCloudinary({
  required String cloudName,
  required String uploadPreset,
  required String filePath,
  required Uint8List fileBytes,
  required String fileName,
}) {
  throw UnsupportedError(
    'Cannot upload to Cloudinary - no platform implementation available.',
  );
}
