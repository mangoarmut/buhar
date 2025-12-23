import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../providers/badge_provider.dart';
import '../providers/user_provider.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _messageRepo = MessageRepository();
  List<Message> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      final messages = await _messageRepo.getMessages(storeId: storeId);
      if (mounted) {
        setState(() {
          _messages = messages;
          _isLoading = false;
        });
        // Update badge counts whenever we reload messages
        // But optimally, we should update read status when opening a message
        Provider.of<BadgeProvider>(context, listen: false).loadCounts();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mesajlar yüklenirken hata: $e')),
        );
      }
    }
  }

  Future<void> _handleReply(Message message) async {
    final controller = TextEditingController(text: message.message + '\n\nYanıt:\n'); 
    // Actually typically we don't quote, just empty. 
    // But let's keep it empty for fresh reply.
    controller.text = '';

    final reply = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${message.name} Yanıtla'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Konu: ${message.subject}', style: TextStyle(color: Colors.grey, fontSize: 12)),
             const SizedBox(height: 12),
             TextField(
               controller: controller,
               maxLines: 5,
               decoration: const InputDecoration(
                 hintText: 'Yanıtınızı buraya yazın...',
                 border: OutlineInputBorder(),
               ),
             ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, controller.text),
            icon: const Icon(LucideIcons.send, size: 16),
            label: const Text('Gönder'),
          ),
        ],
      ),
    );

    if (reply != null && reply.isNotEmpty) {
      try {
        await _messageRepo.replyToMessage(message.id, reply);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Yanıt gönderildi'), backgroundColor: Colors.green),
           );
           _loadMessages();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
        }
      }
    }
  }

  Future<void> _markAsRead(Message message) async {
    // We can optimistically update UI or call API
    // If table has is_read column (which we added via SQL)
    // Model doesn't have isRead yet (only isReadByUser), we might need to update model or trust Repo to fetch dynamic map?
    // Message.fromJson uses whatever fields are there. 
    // If we updated SQL, we should update Message model too to include 'is_read'.
    // Let's assume for now we just call API and reload.
    await _messageRepo.markAsRead(message.id);
    _loadMessages();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_messages.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadMessages,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height - 200,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.mail, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text('Henüz mesaj yok', style: TextStyle(color: Colors.grey.shade500)),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold( // Wrapped in Scaffold to ensure body takes space properly if needed, usually FuseDashboard manages layout though. It was just an overlay before.
    backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DESTEK',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue.shade400)),
                    const Text('Mesajlar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(LucideIcons.refreshCw),
                  onPressed: _loadMessages,
                ),
              ],
            ),
          ),
          
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadMessages,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  // Check if message has 'is_read' field in JSON. Model might drop it if not defined.
                  // We should update Model too. But let's see if we can access raw or just check UI logic.
                  return _buildMessageCard(message);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageCard(Message message) {
    // Hack: Since we didn't update Message model yet, we can't see is_read status easily unless we pass dynamic data.
    // However, let's assume all messages shown here are fetched.
    // Ideally we update Message model.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          onExpansionChanged: (expanded) {
             if (expanded) {
               _markAsRead(message);
             }
          },
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Center(
              child: Text(
                message.name.isNotEmpty ? message.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  message.subject,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              // Unread Indicator (We need model update for this to work perfectly, for now just show if it's new)
              // Actually, since we lack the model field, let's skip the dot until we update the model.
            ],
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  message.name,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatDate(message.createdAt),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              ),
            ],
          ),
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade100)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.mail, size: 16, color: Colors.grey.shade400),
                      const SizedBox(width: 8),
                      SelectableText(
                        message.email,
                        style: const TextStyle(
                          color: Colors.blue, 
                          fontWeight: FontWeight.w500,
                          fontSize: 14
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    message.message,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _handleReply(message),
                        icon: const Icon(LucideIcons.reply, size: 16),
                        label: const Text('Yanıtla'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}
