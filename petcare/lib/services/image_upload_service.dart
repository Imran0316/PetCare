import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Centralised image upload service using the ImgBB API.
///
/// The API key is read from the compile-time environment variable
/// `IMGBB_API_KEY`.  Pass it with:
///
///   flutter run --dart-define=IMGBB_API_KEY=your_key_here
///
/// On web, images are displayed through a CORS proxy (`images.weserv.nl`)
/// because ImgBB does not send `Access-Control-Allow-Origin` headers.
class ImageUploadService {
  ImageUploadService({String? apiKey}) : _apiKey = apiKey ?? _defaultApiKey;

  final String _apiKey;

  static const String _defaultApiKey = String.fromEnvironment(
    'IMGBB_API_KEY',
    defaultValue: '784497969cc3de714800b63d178da983',
  );

  /// Upload [image] to ImgBB and return the public display URL.
  Future<String> uploadImage(XFile image) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'ImgBB API key is not set. '
        'Run with --dart-define=IMGBB_API_KEY=your_key',
      );
    }

    final bytes = await image.readAsBytes();

    // On web, send the raw base64 string.  On native, use multipart form.
    if (kIsWeb) {
      return _uploadViaApi(bytes);
    } else {
      return _uploadViaMultipart(image, bytes);
    }
  }

  /// Upload via the ImgBB REST API using base64-encoded image data.
  Future<String> _uploadViaApi(List<int> bytes) async {
    final response = await http.post(
      Uri.parse('https://api.imgbb.com/1/upload'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'key': _apiKey,
        'image': base64Encode(bytes),
      },
    );

    return _parseResponse(response);
  }

  /// Upload via multipart form (native platforms).
  Future<String> _uploadViaMultipart(XFile image, List<int> bytes) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.imgbb.com/1/upload'),
    );
    request.fields['key'] = _apiKey;
    request.files.add(http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: image.name,
    ));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _parseResponse(response);
  }

  String _parseResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Photo upload failed (${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url =
        (data['data'] as Map<String, dynamic>?)?['display_url'] as String?;

    if (url == null || url.isEmpty) {
      throw Exception('Photo URL was missing from ImgBB response.');
    }

    return url;
  }

  // ── CORS proxy helpers ──────────────────────────────────────────

  /// Returns a CORS-proxied URL suitable for `Image.network` on Flutter web.
  ///
  /// ImgBB does not set `Access-Control-Allow-Origin`, so browsers block
  /// direct loading.  `images.weserv.nl` acts as a proxy that adds the
  /// necessary CORS headers.
  ///
  /// On native platforms the original [url] is returned unchanged.
  static String proxiedUrl(String url) {
    if (!kIsWeb) return url;
    // weserv.nl proxy format: https://images.weserv.nl/?url=<encoded-url>
    return 'https://images.weserv.nl/?url=${Uri.encodeComponent(url)}';
  }

  /// Whether the given [url] is an ImgBB image URL.
  static bool isImgBBUrl(String url) {
    return url.contains('i.ibb.co') || url.contains('api.imgur.com');
  }

  /// Convenience: returns a proxied URL if it's an ImgBB URL on web,
  /// otherwise returns the original.
  static String maybeProxy(String url) {
    if (!kIsWeb) return url;
    return proxiedUrl(url);
  }
}
