// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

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
  final completer = Completer<PickedBrowserFile?>();
  final input = html.FileUploadInputElement()..accept = accept;

  input.onChange.first.then((_) {
    final file = input.files?.isNotEmpty == true ? input.files!.first : null;
    if (file == null) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      return;
    }

    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);

    reader.onLoadEnd.first.then((_) {
      final result = reader.result;
      if (result is ByteBuffer) {
        completer.complete(PickedBrowserFile(
          bytes: Uint8List.view(result),
          name: file.name,
          contentType: file.type.isEmpty ? null : file.type,
        ));
      } else if (result is Uint8List) {
        completer.complete(PickedBrowserFile(
          bytes: result,
          name: file.name,
          contentType: file.type.isEmpty ? null : file.type,
        ));
      } else {
        completer.complete(null);
      }
    });

    reader.onError.first.then((_) {
      if (!completer.isCompleted) {
        completer.completeError(Exception('Failed to read file.'));
      }
    });
  });

  html.window.onFocus.first.then((_) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!completer.isCompleted &&
        (input.files == null || input.files!.isEmpty)) {
      completer.complete(null);
    }
  });

  input.click();
  return completer.future;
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

  final formData = html.FormData();
  formData.appendBlob(
    'file',
    html.Blob([bytes], contentType ?? 'application/octet-stream'),
    fileName,
  );
  formData.append('upload_preset', trimmedPreset);

  final response = await html.HttpRequest.request(
    'https://api.cloudinary.com/v1_1/$trimmedCloudName/image/upload',
    method: 'POST',
    sendData: formData,
  );

  final body = response.responseText;
  final decoded = body == null || body.isEmpty
      ? <String, dynamic>{}
      : jsonDecode(body) as Map<String, dynamic>;

  final status = response.status ?? 0;
  if (status < 200 || status >= 300) {
    final error = decoded['error'];
    final message = error is Map<String, dynamic>
        ? (error['message']?.toString() ?? 'Cloudinary upload failed.')
        : 'Cloudinary upload failed.';
    throw Exception(message);
  }

  final secureUrl = decoded['secure_url']?.toString();
  if (secureUrl == null || secureUrl.isEmpty) {
    throw Exception('Cloudinary did not return a secure URL.');
  }

  return CloudinaryUploadResult(
    secureUrl: secureUrl,
    publicId: decoded['public_id']?.toString(),
  );
}

Future<bool> ensureBrowserNotificationPermission() async {
  if (!html.Notification.supported) {
    return false;
  }
  if (html.Notification.permission == 'granted') {
    return true;
  }
  if (html.Notification.permission == 'denied') {
    return false;
  }
  final permission = await html.Notification.requestPermission();
  return permission == 'granted';
}

void showBrowserSystemNotification(String title, String body) {
  if (!html.Notification.supported ||
      html.Notification.permission != 'granted') {
    return;
  }
  html.Notification(title, body: body, icon: 'icons/Icon-192.png');
}
