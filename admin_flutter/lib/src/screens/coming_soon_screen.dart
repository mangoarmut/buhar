import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ComingSoonScreen extends StatelessWidget {
  final String title;
  final String? description;
  final IconData? icon;

  const ComingSoonScreen({
    super.key, 
    this.title = 'Yakında', 
    this.description,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon ?? LucideIcons.hammer, 
              size: 48, 
              color: Theme.of(context).primaryColor
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            description ?? 'Bu modül geliştirme aşamasındadır.\nÇok yakında hizmetinizde olacak.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, height: 1.5),
          ),
        ],
      ),
    );
  }
}
