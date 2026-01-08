import 'dart:typed_data';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_upload_service.dart';

class CommonImagePicker extends StatefulWidget {
  final String? initialImageUrl;
  final String uploadPath;
  final Function(String url) onUploadComplete;
  final Function(XFile file)? onImagePicked;
  final double? width;
  final double? height;
  final String label;
  final BoxFit fit;

  const CommonImagePicker({
    super.key,
    this.initialImageUrl,
    required this.uploadPath,
    required this.onUploadComplete,
    this.onImagePicked,
    this.width,
    this.height,
    this.label = 'Görsel Yükle',
    this.fit = BoxFit.cover,
  });

  @override
  State<CommonImagePicker> createState() => _CommonImagePickerState();
}

class _CommonImagePickerState extends State<CommonImagePicker> {
  final _uploadService = ImageUploadService(apiBaseUrl: 'https://hlwlikit.com'); // Default fallback
  bool _isUploading = false;
  String? _currentUrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _uploadService.setContext(context);
    _currentUrl = widget.initialImageUrl;
  }

  Future<void> _pickAndUpload() async {
    setState(() {
      _isUploading = true;
      _error = null;
    });

    try {
      // Use helper from service if available, or just implement picker here
      // Let's implement robust picker logic supporting both mobile and web
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true, // Needed for web and some platforms to get bytes immediately
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;
        final name = file.name;
        
        if (bytes != null) {
          // Upload
          final url = await _uploadService.uploadImage(bytes, name);
          
          if (url != null) {
            setState(() {
              _currentUrl = url;
            });
            widget.onUploadComplete(url);
          } else {
             setState(() => _error = 'Yükleme başarısız');
          }
        }
      }
    } catch (e) {
      setState(() => _error = 'Hata: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _isUploading ? null : _pickAndUpload,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: widget.width ?? double.infinity,
            height: widget.height ?? 200,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightBorder, style: BorderStyle.solid),
              image: _currentUrl != null 
                  ? DecorationImage(
                      image: NetworkImage(_currentUrl!), 
                      fit: widget.fit,
                      colorFilter: _isUploading ? ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.multiply) : null
                    )
                  : null,
            ),
            child: _isUploading 
              ? const Center(child: CircularProgressIndicator())
              : _currentUrl != null 
                  ? Stack(
                      children: [
                        Positioned(
                          right: 8, top: 8,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 16,
                            child: Icon(LucideIcons.edit2, size: 16, color: Colors.blue),
                          ),
                        )
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.imagePlus, size: 32, color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(widget.label, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        const Text('Sürükle veya tıklayıp seç', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ),
      ],
    );
  }
}
