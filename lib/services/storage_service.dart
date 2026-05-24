import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProductImage(String userId, File file) async {
    try {
      // 1. Compress Image
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        '${DateTime.now().millisecondsSinceEpoch}_compressed.jpg',
      );

      final XFile? compressedFile =
          await FlutterImageCompress.compressAndGetFile(
            file.absolute.path,
            targetPath,
            quality: 70,
            format: CompressFormat.jpeg,
          );

      if (compressedFile == null) {
        throw Exception('Failed to compress image');
      }

      final File finalFile = File(compressedFile.path);

      // 2. Upload Compressed Image
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final ref = _storage.ref().child('users/$userId/products/$fileName');

      final uploadTask = await ref.putFile(finalFile);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // 3. Clean up temp file
      if (await finalFile.exists()) {
        await finalFile.delete();
      }

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> deleteImage(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // Ignore if file doesn't exist
    }
  }
}
