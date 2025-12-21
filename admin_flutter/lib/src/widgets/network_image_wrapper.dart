import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class NetworkImageWrapper extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final Color? placeholderColor;
  final IconData? placeholderIcon;

  const NetworkImageWrapper({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 8.0,
    this.placeholderColor,
    this.placeholderIcon,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        imageUrl!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Image Load Error ($imageUrl): $error');
          return _buildPlaceholder(context, isError: true);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: placeholderColor ?? Theme.of(context).dividerColor.withOpacity(0.1),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, {bool isError = false}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: placeholderColor ?? Theme.of(context).dividerColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          isError ? LucideIcons.alertCircle : (placeholderIcon ?? LucideIcons.image),
          color: isError ? Colors.red.withOpacity(0.5) : Theme.of(context).dividerColor,
          size: (width != null && width! < 50) ? 16 : 24,
        ),
      ),
    );
  }
}
