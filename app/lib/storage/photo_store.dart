import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Abstraction for storing and retrieving captured photo bytes by [photoPath].
abstract class PhotoStore {
  Future<String> savePhoto(String id, Uint8List bytes);
  Future<Uint8List?> loadPhoto(String photoPath);
  String computeSha256(Uint8List bytes) => sha256.convert(bytes).toString();
}

/// In-memory photo store for tests, web, and ephemeral demo runs.
class MemoryPhotoStore extends PhotoStore {
  final Map<String, Uint8List> _blobs = {};

  @override
  Future<String> savePhoto(String id, Uint8List bytes) async {
    final key = 'mem://$id.jpg';
    _blobs[key] = bytes;
    return key;
  }

  @override
  Future<Uint8List?> loadPhoto(String photoPath) async => _blobs[photoPath];

  void putRaw(String photoPath, Uint8List bytes) {
    _blobs[photoPath] = bytes;
  }

  String? toBase64(String photoPath) {
    final bytes = _blobs[photoPath];
    if (bytes == null) return null;
    return base64Encode(bytes);
  }
}
