import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Share-sheet handoff for Stage 6 (§10 Layer 3).
abstract class SharePort {
  Future<void> shareCaseFile({
    required String fileName,
    required String jsonContent,
    required String subject,
    required String text,
  });
}

class PlatformSharePort implements SharePort {
  @override
  Future<void> shareCaseFile({
    required String fileName,
    required String jsonContent,
    required String subject,
    required String text,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonContent));
    final file = XFile.fromData(
      bytes,
      name: fileName,
      mimeType: 'application/json',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        subject: subject,
        text: text,
      ),
    );
  }
}
