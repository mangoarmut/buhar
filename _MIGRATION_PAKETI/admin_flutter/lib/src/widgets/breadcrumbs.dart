import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';

class Breadcrumbs extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const Breadcrumbs({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final path = _getPath(selectedIndex);

    return Row(
      children: [
        // Home Icon
        InkWell(
          onTap: () => onItemSelected(0),
          borderRadius: BorderRadius.circular(4),
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(LucideIcons.home, size: 16, color: AppColors.slate400),
          ),
        ),
        
        // Dynamic Breadcrumbs
        for (var i = 0; i < path.length; i++) ...[
          const Icon(LucideIcons.chevronRight, size: 14, color: AppColors.slate300),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              path[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: i == path.length - 1 ? FontWeight.w600 : FontWeight.w500,
                color: i == path.length - 1 ? AppColors.slate700 : AppColors.slate500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<String> _getPath(int index) {
    // Map index to Group > Page
    String group = '';
    String page = '';

    // YONETIM
    if (index == 0) return ['Yönetim', 'Genel Bakış'];
    if (index == 1) return ['Yönetim', 'Analitik'];
    if (index == 17) return ['Yönetim', 'Platform Dashboard'];
    if (index == 23) return ['Yönetim', 'Finans'];

    // E-TICARET
    if ([2,3,10,11,4,5,21,18,15,13,16].contains(index)) {
      group = 'E-Ticaret';
      if (index == 2) page = 'Siparişler';
      if (index == 3) page = 'Ürünler';
      if (index == 10) page = 'Markalar';
      if (index == 11) page = 'Kategoriler';
      if (index == 4) page = 'Müşteriler';
      if (index == 5) page = 'Stok Yönetimi';
      if (index == 21) page = 'Özellikler';
      if (index == 18) page = 'Stok Talepleri';
      if (index == 15) page = 'Değerlendirmeler';
      if (index == 13) page = 'Kuponlar';
      if (index == 16) page = 'Kampanyalar';
    }

    // ICERIK
    if ([19,20].contains(index)) {
      group = 'İçerik';
      if (index == 19) page = 'Sayfalar';
      if (index == 20) page = 'Blog Yazıları';
    }

    // AYARLAR
    if ([6,7,8,12,14,22].contains(index)) {
      group = 'Ayarlar';
      if (index == 6) page = 'Mağaza Ayarları';
      if (index == 12) page = 'Ödeme Yöntemleri';
      if (index == 14) page = 'Kargo Firmaları';
      if (index == 7) page = 'Kullanıcılar';
      if (index == 8) page = 'Bildirimler';
      if (index == 22) page = 'Marka Görünümü';
    }

    // DESTEK
    if (index == 9) {
      group = 'Destek';
      page = 'Mesajlar';
    }

    if (group.isEmpty) return ['Sayfa Bulunamadı'];
    return [group, page];
  }
}
