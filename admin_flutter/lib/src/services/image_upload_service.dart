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
  BuildContext? _lastContext; // Store context for error display

  ImageUploadService({required this.apiBaseUrl});
  
  void setContext(BuildContext context) {
    _lastContext = context;
  }

  void _showError(String message) {
    print('Upload Error: $message');
    if (_lastContext != null && _lastContext!.mounted) {
      ScaffoldMessenger.of(_lastContext!).showSnackBar(
        SnackBar(content: Text('Resim Yükleme Hatası: $message'), backgroundColor: Colors.red, duration: const Duration(seconds: 5)),
      );
    }
  }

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

      // 2. Get Presigned URL from Edge Function
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        _showError('Oturum bulunamadı. Lütfen tekrar giriş yapın.');
        return null;
      }

      print('Calling upload-image Edge Function...');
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
      
      print('Edge Function Response Status: ${res.status}');
      print('Edge Function Response Data: ${res.data}');
      
      if (res.status != 200) {
        final errorMsg = res.data?['error'] ?? 'Edge Function hatası (${res.status})';
        _showError(errorMsg);
        return null;
      }
      
      final data = res.data;
      final uploadUrl = data['uploadUrl'];
      final publicUrl = data['publicUrl'];

      if (uploadUrl == null) {
        _showError('Upload URL alınamadı: ${res.data}');
        return null;
      }

      print('Got upload URL. Uploading ${finalBytes.length} bytes to R2...');

      // 3. Upload File to R2
      final uploadRes = await http.put(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': finalContentType},
        body: finalBytes,
      );

      print('R2 Upload Response: ${uploadRes.statusCode}');

      if (uploadRes.statusCode != 200) {
        _showError('R2 yükleme başarısız: ${uploadRes.statusCode} - ${uploadRes.body.substring(0, 100)}');
        return null;
      }

      print('Upload successful! Public URL: $publicUrl');
      return publicUrl;
    } catch (e, stack) {
      print('Error uploading image: $e');
      print('Stack trace: $stack');
      _showError('$e');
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
