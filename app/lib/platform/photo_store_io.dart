import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../storage/photo_store.dart';

PhotoStore createPlatformPhotoStore() => FilePhotoStore();

/// File-backed photo store for Android/macOS/iOS.
class FilePhotoStore extends PhotoStore {
  @override
  Future<String> savePhoto(String id, Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(dir.path, 'photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    final file = File(p.join(photosDir.path, '$id.jpg'));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List?> loadPhoto(String photoPath) async {
    if (photoPath.startsWith('mem://')) {
      return null;
    }
    final file = File(photoPath);
    if (await file.exists()) {
      return file.readAsBytes();
    }
    return null;
  }
}
