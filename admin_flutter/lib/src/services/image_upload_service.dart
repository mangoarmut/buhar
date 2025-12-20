import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageUploadService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String?> uploadImage(Uint8List bytes, String filename) async {
    try {
      // Compress and convert to WebP
      final Uint8List compressedBytes = await FlutterImageCompress.compressWithList(
        bytes,
        minHeight: 1080, // Reasonable max height
        minWidth: 1080,  // Reasonable max width
        quality: 75,
        format: CompressFormat.webp,
      );

      // Ensure filename ends with .webp
      final nameWithoutExt = filename.split('.').first;
      final String path = 'product_images/${DateTime.now().millisecondsSinceEpoch}_$nameWithoutExt.webp';
      
      await _client.storage.from('products').uploadBinary(
        path,
        compressedBytes,
        fileOptions: const FileOptions(
          upsert: true,
          contentType: 'image/webp',
        ),
      );

      final String publicUrl = _client.storage.from('products').getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}

