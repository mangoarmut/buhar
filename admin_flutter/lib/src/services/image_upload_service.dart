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
      // 1. Get Presigned URL
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) throw Exception('No active session');

      // Use Supabase Edge Function URL (Local or Prod based on env)
      // For local dev with 'supabase functions serve', it's usually on port 54321
      final functionUrl = '$apiBaseUrl/functions/v1/upload-image?filename=$filename&contentType=$contentType';
      
      // If apiBaseUrl is localhost:3000 (Next.js), we need to change it to Supabase Functions URL
      // But for now, let's assume apiBaseUrl in run_local.sh points to the right place or we override it here.
      // ACTUALLY: The user wants to decouple from Next.js, so we should use Supabase URL.
      // But wait, apiBaseUrl is currently injected.
      
      // Let's use the Supabase Client's URL if possible, or construct it.
      // Improved: Use Supabase.instance.client.functions.invoke() which is the cleanest Flutter way!
      
      // Re-writing the logic to use Supabase SDK for Functions
      final res = await Supabase.instance.client.functions.invoke(
        'upload-image',
        method: HttpMethod.get,
        queryParameters: {
          'filename': filename,
          'contentType': contentType,
        },
      );
      
      final data = res.data; // invoke returns dynamic data directly
      // Adjust parsing based on whether data is string or map (usually map if json response)
      
      final uploadUrl = data['uploadUrl'];
      final publicUrl = data['publicUrl'];

      if (uploadUrl == null) throw Exception('No uploadUrl in response');

      print('Got upload URL. Uploading...');

      // 2. Upload File
      final uploadRes = await http.put(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': contentType},
        body: bytes,
      );

      if (uploadRes.statusCode != 200) {
        throw Exception('Failed to upload file to storage: ${uploadRes.statusCode}');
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
