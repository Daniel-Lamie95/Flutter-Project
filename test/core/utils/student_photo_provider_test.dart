import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launchpathprojectfinal/core/utils/student_photo_provider.dart';

void main() {
  test('uses the default asset for a missing photo URL', () {
    final provider = studentPhotoProvider(null);

    expect(provider, isA<AssetImage>());
    expect((provider as AssetImage).assetName, defaultStudentPhotoAsset);
    expect(
      (studentPhotoProvider('') as AssetImage).assetName,
      defaultStudentPhotoAsset,
    );
  });

  test('uses the stored path for local photos and legacy asset paths', () {
    expect(studentPhotoProvider('/photos/student.jpg'), isA<FileImage>());

    final assetProvider = studentPhotoProvider('Skills/student_pfp.jpg');
    expect(assetProvider, isA<AssetImage>());
    expect((assetProvider as AssetImage).assetName, 'Skills/student_pfp.jpg');
  });
}
