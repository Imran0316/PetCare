import 'dart:typed_data';

import 'package:cloudinary_public/cloudinary_public.dart';

Future<String> uploadToCloudinary({
  required String cloudName,
  required String uploadPreset,
  required String filePath,
  required Uint8List fileBytes,
  required String fileName,
}) async {
  final cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

  final cloudinaryFile = await CloudinaryFile.fromFutureByteData(
    Future.value(fileBytes.buffer.asByteData()),
    identifier: fileName,
    resourceType: CloudinaryResourceType.Image,
  );

  final response = await cloudinary.uploadFile(cloudinaryFile);

  return response.secureUrl;
}
