import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Builds an image part the backend's multer filter accepts: the filename
/// extension AND the part content-type must be jpeg/jpg/png/gif/webp
/// (Dio's default `application/octet-stream` is rejected).
Future<MultipartFile> imageMultipartFile(
  String path, {
  String baseName = 'image',
}) async {
  final extension = _extensionOf(path);
  final subtype = switch (extension) {
    'jpg' || 'jpeg' => 'jpeg',
    'png' => 'png',
    'webp' => 'webp',
    'gif' => 'gif',
    _ => throw const ApiException(
      ApiErrorCode.invalidImage,
      message: 'Unsupported image type',
    ),
  };
  return MultipartFile.fromFile(
    path,
    filename: '$baseName.${extension == 'jpeg' ? 'jpg' : extension}',
    contentType: DioMediaType('image', subtype),
  );
}

String _extensionOf(String path) {
  final name = path.split(RegExp(r'[\\/]')).last;
  final dot = name.lastIndexOf('.');
  return dot == -1 ? '' : name.substring(dot + 1).toLowerCase();
}
