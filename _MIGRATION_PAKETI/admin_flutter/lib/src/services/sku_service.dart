import 'dart:math';

/// SKU Generation Service
/// Format: {CATEGORY_CODE}-{4_ALPHANUMERIC}
/// Variant: {PARENT_SKU}-{COLOR_CODE}-{SIZE}
class SkuService {
  static final _random = Random.secure();
  
  /// Category name to code mapping
  static const Map<String, String> categoryCodeMap = {
    // Turkish
    'tişört': 'TSH',
    't-shirt': 'TSH',
    'pantolon': 'PNT',
    'elbise': 'ELB',
    'gömlek': 'GMK',
    'ceket': 'CKT',
    'mont': 'MNT',
    'ayakkabı': 'AYK',
    'çanta': 'CNT',
    'aksesuar': 'AKS',
    'takı': 'TKI',
    'saat': 'SAT',
    'elektronik': 'ELK',
    'telefon': 'TLF',
    'bilgisayar': 'BLG',
    'ev': 'EVM',
    'mutfak': 'MTF',
    'mobilya': 'MBL',
    'spor': 'SPR',
    'outdoor': 'OUT',
    'çocuk': 'COC',
    'bebek': 'BBK',
    'kozmetik': 'KZM',
    'parfüm': 'PRF',
    // English fallbacks
    'clothing': 'CLO',
    'shoes': 'SHO',
    'bags': 'BAG',
    'accessories': 'ACC',
    'electronics': 'ELK',
    'home': 'HOM',
    'sports': 'SPR',
    'kids': 'KID',
    'beauty': 'BTY',
  };

  /// Color name to code mapping
  static const Map<String, String> colorCodeMap = {
    // Turkish
    'kırmızı': 'KR',
    'mavi': 'MV',
    'lacivert': 'LC',
    'siyah': 'SY',
    'beyaz': 'BY',
    'yeşil': 'YS',
    'sarı': 'SR',
    'turuncu': 'TR',
    'mor': 'MR',
    'pembe': 'PM',
    'gri': 'GR',
    'kahverengi': 'KH',
    'bej': 'BJ',
    'ekru': 'EK',
    'bordo': 'BR',
    'haki': 'HK',
    // English
    'red': 'RD',
    'blue': 'BL',
    'black': 'BK',
    'white': 'WH',
    'green': 'GR',
    'yellow': 'YL',
    'orange': 'OR',
    'purple': 'PR',
    'pink': 'PK',
    'gray': 'GY',
    'grey': 'GY',
    'brown': 'BN',
    'navy': 'NV',
  };

  /// Size standardization
  static const Map<String, String> sizeCodeMap = {
    'extra small': 'XS',
    'small': 'S',
    'medium': 'M',
    'large': 'L',
    'extra large': 'XL',
    'xxl': 'XXL',
    '2xl': 'XXL',
    'xxxl': 'XXXL',
    '3xl': 'XXXL',
    // Already short
    'xs': 'XS',
    's': 'S',
    'm': 'M',
    'l': 'L',
    'xl': 'XL',
    // Numeric (pass through)
  };

  /// Generate random 4-character alphanumeric code
  static String _generateCode([int length = 4]) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // No I/O/0/1 for clarity
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  /// Get category code from category name
  static String getCategoryCode(String? categoryName) {
    if (categoryName == null || categoryName.isEmpty) return 'PRD';
    
    final normalized = categoryName.toLowerCase().trim();
    
    // Direct match
    if (categoryCodeMap.containsKey(normalized)) {
      return categoryCodeMap[normalized]!;
    }
    
    // Partial match
    for (var key in categoryCodeMap.keys) {
      if (normalized.contains(key) || key.contains(normalized)) {
        return categoryCodeMap[key]!;
      }
    }
    
    // Fallback: First 3 letters uppercase
    if (categoryName.length >= 3) {
      return categoryName.substring(0, 3).toUpperCase().replaceAll(RegExp(r'[^A-Z]'), 'X');
    }
    
    return 'PRD';
  }

  /// Get color code from color name
  static String getColorCode(String? colorName) {
    if (colorName == null || colorName.isEmpty) return '';
    
    final normalized = colorName.toLowerCase().trim();
    
    if (colorCodeMap.containsKey(normalized)) {
      return colorCodeMap[normalized]!;
    }
    
    // Fallback: First 2 letters
    return colorName.length >= 2 
        ? colorName.substring(0, 2).toUpperCase() 
        : colorName.toUpperCase();
  }

  /// Get size code 
  static String getSizeCode(String? size) {
    if (size == null || size.isEmpty) return '';
    
    final normalized = size.toLowerCase().trim();
    
    if (sizeCodeMap.containsKey(normalized)) {
      return sizeCodeMap[normalized]!;
    }
    
    // Numeric sizes pass through
    if (RegExp(r'^\d+$').hasMatch(size)) {
      return size;
    }
    
    return size.toUpperCase();
  }

  /// Generate product SKU
  /// Format: {CATEGORY_CODE}-{RANDOM4}
  static String generateProductSku({String? categoryName}) {
    final catCode = getCategoryCode(categoryName);
    final randomPart = _generateCode(4);
    return '$catCode-$randomPart';
  }

  /// Generate variant SKU
  /// Format: {PARENT_SKU}-{COLOR_CODE}-{SIZE_CODE}
  static String generateVariantSku({
    required String parentSku,
    String? color,
    String? size,
  }) {
    final parts = [parentSku];
    
    final colorCode = getColorCode(color);
    if (colorCode.isNotEmpty) parts.add(colorCode);
    
    final sizeCode = getSizeCode(size);
    if (sizeCode.isNotEmpty) parts.add(sizeCode);
    
    // If no options, add random suffix
    if (parts.length == 1) {
      parts.add(_generateCode(2));
    }
    
    return parts.join('-');
  }

  /// Check if SKU follows standard format
  static bool isStandardFormat(String? sku) {
    if (sku == null || sku.isEmpty) return false;
    
    // Pattern: XXX-XXXX or XXX-XXXX-XX-XX
    final pattern = RegExp(r'^[A-Z]{2,4}-[A-Z0-9]{3,6}(-[A-Z0-9]{1,4})*$');
    return pattern.hasMatch(sku);
  }
}
