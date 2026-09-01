import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'upload/cloudinary_upload_stub.dart'
    if (dart.library.js_interop) 'upload/cloudinary_upload_web.dart';

/// Centralised image upload service using Cloudinary.
///
/// Uploads images via unsigned preset and returns a secure URL.
/// Cloud Name and Upload Preset are configured via compile-time env vars.
class ImageUploadService {
  static const _cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
    defaultValue: 'ahci5qr7',
  );

  static const _uploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
    defaultValue: 'petcare_uns',
  );

  /// Upload [image] to Cloudinary and return the secure image URL.
  Future<String> uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();

    try {
      final url = await uploadToCloudinary(
        cloudName: _cloudName,
        uploadPreset: _uploadPreset,
        filePath: image.path,
        fileBytes: bytes,
        fileName: image.name,
      );
      debugPrint('Image uploaded to Cloudinary: $url');
      return url;
    } catch (e) {
      throw Exception('Image upload failed: $e');
    }
  }

  /// Returns the URL as-is (Cloudinary URLs don't need proxying).
  static String maybeProxy(String url) => url;

  /// Returns a CORS-proxied URL suitable for `Image.network` on Flutter web.
  static String proxiedUrl(String url) => url;

  /// Whether the given [url] is a Cloudinary URL.
  static bool isCloudinaryUrl(String url) {
    return url.contains('res.cloudinary.com');
  }

  /// Whether the given [url] is a Firebase Storage URL.
  static bool isFirebaseUrl(String url) {
    return url.contains('firebasestorage.googleapis.com');
  }

  /// Whether the given [url] is a FreeImage URL (legacy).
  static bool isFreeImageUrl(String url) {
    return url.contains('freeimage.host') || url.contains('iili.io');
  }

  /// Whether the given [url] is an ImgBB image URL (legacy).
  static bool isImgBBUrl(String url) {
    return url.contains('i.ibb.co') || url.contains('api.imgur.com');
  }
}
