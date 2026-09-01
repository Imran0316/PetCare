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

  final response = await cloudinary.uploadFile(
    CloudinaryFile.fromFile(filePath, resourceType: CloudinaryResourceType.Image),
  );

  return response.secureUrl;
}
