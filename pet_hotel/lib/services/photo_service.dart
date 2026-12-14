import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mengambil, menyimpan, menghapus, dan membagikan foto harian hewan.
class PhotoService {
  PhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Ambil foto dari kamera atau galeri, lalu salin ke folder aplikasi agar
  /// tetap ada walau file aslinya dihapus. Null bila pengguna membatalkan.
  Future<String?> pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 80,
    );
    if (picked == null) return null;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'log_photos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    final ext =
        p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final target =
        p.join(dir.path, 'log_${DateTime.now().millisecondsSinceEpoch}$ext');
    await File(picked.path).copy(target);
    return target;
  }

  /// Hapus file foto (diabaikan bila file sudah tidak ada).
  Future<void> delete(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Gagal menghapus file foto tidak boleh menggagalkan penghapusan data.
    }
  }

  /// Bagikan pesan (dan foto, bila ada) lewat WhatsApp / aplikasi lain.
  Future<void> share({required String text, String? photoPath}) async {
    final hasPhoto = photoPath != null && File(photoPath).existsSync();
    await SharePlus.instance.share(ShareParams(
      text: text,
      files: hasPhoto ? [XFile(photoPath)] : null,
    ));
  }
}
