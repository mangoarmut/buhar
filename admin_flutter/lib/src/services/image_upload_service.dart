import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

class ImageUploadService {
  final String apiBaseUrl;
  final ImagePicker _picker = ImagePicker();

  ImageUploadService({required this.apiBaseUrl});
  Future<String?> uploadImage(Uint8List bytes, String filename, {String contentType = 'image/jpeg'}) async {
    try {
      Uint8List finalBytes;
      String finalFilename;
      String finalContentType;

      // 1. Try to compress to WebP (may fail on some platforms)
      try {
        print('Compressing image to WebP...');
        final webpBytes = await FlutterImageCompress.compressWithList(
          bytes,
          format: CompressFormat.webp,
          quality: 80,
        );
        finalBytes = webpBytes;
        finalFilename = '${filename.split('.').first}.webp';
        finalContentType = 'image/webp';
        print('Compression successful: ${bytes.length} -> ${webpBytes.length} bytes');
      } catch (compressError) {
        // Fallback: use original bytes if compression fails (mobile browser issue)
        print('Compression failed, using original: $compressError');
        finalBytes = bytes;
        finalFilename = filename;
        finalContentType = contentType;
      }

      // 2. Get Presigned URL
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) throw Exception('No active session');

      final res = await Supabase.instance.client.functions.invoke(
        'upload-image',
        method: HttpMethod.get,
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
        },
        queryParameters: {
          'filename': finalFilename,
          'contentType': finalContentType,
        },
      );
      
      final data = res.data;
      final uploadUrl = data['uploadUrl'];
      final publicUrl = data['publicUrl'];

      if (uploadUrl == null) throw Exception('No uploadUrl in response: ${res.data}');

      print('Got upload URL. Uploading ${finalBytes.length} bytes...');

      // 3. Upload File
      final uploadRes = await http.put(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': finalContentType},
        body: finalBytes,
      );

      if (uploadRes.statusCode != 200) {
        throw Exception('Failed to upload file to storage: ${uploadRes.statusCode} - ${uploadRes.body}');
      }

      print('Upload successful! Public URL: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }


  Future<String?> pickAndUploadImage({
    required BuildContext context,
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return null;

      final bytes = await image.readAsBytes();
      return await uploadImage(bytes, image.name, contentType: image.mimeType ?? 'image/jpeg');
      
    } catch (e) {
      print('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Resim seçilemedi: $e'), backgroundColor: Colors.red),
      );
      return null;
    }
  }
}
