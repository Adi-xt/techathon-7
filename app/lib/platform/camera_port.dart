import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

export 'demo_bottle_generator.dart';

abstract class CameraPort {
  Future<Uint8List?> pickFromCamera();
  Future<Uint8List?> pickFromGallery();
}

class ImagePickerCameraPort implements CameraPort {
  ImagePickerCameraPort({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pickFromCamera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );
    return file?.readAsBytes();
  }

  @override
  Future<Uint8List?> pickFromGallery() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );
    return file?.readAsBytes();
  }
}
