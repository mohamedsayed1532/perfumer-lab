import 'dart:io';
import 'package:flutter_image_compress_lite/flutter_image_compress_lite.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LabPhotoService {
  LabPhotoService._();
  static final LabPhotoService instance = LabPhotoService._();

  final ImagePicker _picker = ImagePicker();

  /// Picks an image, compresses it to max 1080px JPEG (q=78), and saves it
  /// inside app documents under `lab_photos/<folder>/`.
  Future<File?> pickAndSavePhoto({
    required ImageSource source,
    required String folder,
    required String prefix,
  }) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return null;

    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'lab_photos', folder));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final targetPath = p.join(
      dir.path,
      '${prefix}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    try {
      return await FlutterImageCompress.compressAndGetFile(
        picked.path,
        targetPath,
        minWidth: 1080,
        minHeight: 1080,
        quality: 78,
      );
    } catch (_) {
      return File(picked.path).copy(targetPath);
    }
  }
}
