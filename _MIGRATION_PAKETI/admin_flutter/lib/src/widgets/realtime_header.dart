import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RealTimeHeader extends StatelessWidget {
  final VoidCallback onMessageTap;
  final VoidCallback onNotificationTap;

  const RealTimeHeader({
    super.key,
    required this.onMessageTap,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildStreamIcon(
          context: context,
          icon: LucideIcons.mail,
          table: 'contact_messages',
          onTap: onMessageTap,
        ),
        const SizedBox(width: 16),
        _buildStreamIcon(
          context: context,
          icon: LucideIcons.bell,
          table: 'notifications',
          onTap: onNotificationTap,
        ),
      ],
    );
  }

  Widget _buildStreamIcon({
    required BuildContext context,
    required IconData icon,
    required String table,
    required VoidCallback onTap,
  }) {
    // Listen to real-time count of unread items
    final stream = Supabase.instance.client
        .from(table)
        .stream(primaryKey: ['id'])
        .eq('is_read', false); 

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.hasData ? snapshot.data!.length : 0;
        
        return Stack(
          clipBehavior: Clip.none,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(50),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, size: 22, color: Colors.grey.shade700),
              ),
            ),
            if (count > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.white, blurRadius: 0, spreadRadius: 2), // White border effect
                    ],
                  ),
                  constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                  child: Center(
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
