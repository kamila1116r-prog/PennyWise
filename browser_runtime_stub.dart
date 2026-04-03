import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class PickedBrowserFile {
  final Uint8List bytes;
  final String name;
  final String? contentType;

  const PickedBrowserFile({
    required this.bytes,
    required this.name,
    this.contentType,
  });
}

class CloudinaryUploadResult {
  final String secureUrl;
  final String? publicId;

  const CloudinaryUploadResult({
    required this.secureUrl,
    this.publicId,
  });
}

Future<PickedBrowserFile?> pickBrowserFile({String accept = 'image/*'}) async {
  return null;
}

Future<CloudinaryUploadResult> uploadImageToCloudinary({
  required Uint8List bytes,
  required String fileName,
  required String cloudName,
  required String uploadPreset,
  String? contentType,
}) async {
  final trimmedCloudName = cloudName.trim();
  final trimmedPreset = uploadPreset.trim();
  if (trimmedCloudName.isEmpty) {
    throw Exception('Cloudinary cloud name is missing.');
  }
  if (trimmedPreset.isEmpty) {
    throw Exception('Cloudinary upload preset is missing.');
  }

  final uri = Uri.parse('https://api.cloudinary.com/v1_1/$trimmedCloudName/image/upload');
  final request = http.MultipartRequest('POST', uri);
  request.fields['upload_preset'] = trimmedPreset;

  final mediaType = contentType != null
      ? MediaType.parse(contentType)
      : MediaType('application', 'octet-stream');

  request.files.add(http.MultipartFile.fromBytes('file', bytes,
      filename: fileName, contentType: mediaType));

  final streamed = await request.send();
  final resp = await http.Response.fromStream(streamed);
  final status = resp.statusCode;
  if (status < 200 || status >= 300) {
    String message = 'Cloudinary upload failed with status $status';
    try {
      final decoded = resp.body.isNotEmpty ? resp.body : '';
      message = decoded;
    } catch (_) {}
    throw Exception(message);
  }

  final body = resp.body;
  // try to parse secure_url
  try {
    final decoded = body.isEmpty ? <String, dynamic>{} : jsonDecode(body) as Map<String, dynamic>;
    final secureUrl = decoded['secure_url']?.toString();
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary did not return a secure URL.');
    }
    return CloudinaryUploadResult(
      secureUrl: secureUrl,
      publicId: decoded['public_id']?.toString(),
    );
  } catch (e) {
    throw Exception('Cloudinary upload failed: $e');
  }
}

Future<bool> ensureBrowserNotificationPermission() async {
  return false;
}

void showBrowserSystemNotification(String title, String body) {}
