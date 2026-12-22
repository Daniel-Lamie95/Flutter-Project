import 'package:flutter/painting.dart';

import 'student_photo_web.dart'
    if (dart.library.io) 'student_photo_io.dart'
    as student_photo_local;

const defaultStudentPhotoAsset = 'assets/default_pfp.jpg';

ImageProvider<Object> studentPhotoProvider(String? photoUrl) {
  final path = photoUrl?.trim();
  if (path == null || path.isEmpty) {
    return const AssetImage(defaultStudentPhotoAsset);
  }

  final uri = Uri.tryParse(path);
  if (uri?.scheme == 'file') {
    return student_photo_local.fromUri(uri!);
  }
  if (path.startsWith('/') ||
      path.startsWith(r'\') ||
      RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(path)) {
    return student_photo_local.fromPath(path);
  }

  return AssetImage(path);
}
