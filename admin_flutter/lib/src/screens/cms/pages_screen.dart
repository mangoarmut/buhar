import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/cms.dart';
import '../../repositories/cms_repository.dart';
import '../../widgets/admin_layout.dart';

class PagesScreen extends StatefulWidget {
  const PagesScreen({super.key});

  @override
  State<PagesScreen> createState() => _PagesScreenState();
}

class _PagesScreenState extends State<PagesScreen> {
  final _cmsRepo = CmsRepository();
  List<StorePage> _pages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPages();
  }

  Future<void> _loadPages() async {
    setState(() => _isLoading = true);
    try {
      final pages = await _cmsRepo.getPages();
      setState(() {
        _pages = pages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _showEditor({StorePage? page}) async {
    final titleController = TextEditingController(text: page?.title);
    final slugController = TextEditingController(text: page?.slug);
    final contentController = TextEditingController(text: page?.contentHtml);
    
    String selectedTemplate = page?.template ?? 'fullwidth';
    bool isPublished = page?.isPublished ?? false;

    // Template options for pages
    final templates = {
      'fullwidth': '📄 Tam Genişlik (Hakkımızda, İletişim)',
      'minimal': '📝 Minimal (Yasal Sayfalar)',
      'sidebar': '📚 Kenar Çubuklu (SSS, Yardım)',
      'landing': '🚀 Landing Page (Hero + Sections)',
    };

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 900,
          height: 700,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    page == null ? '✨ Yeni Sayfa' : '✏️ Sayfayı Düzenle',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: Title + Slug
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: titleController,
                              decoration: const InputDecoration(
                                labelText: 'Sayfa Başlığı',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(LucideIcons.type),
                              ),
                              onChanged: (val) {
                                if (page == null && val.isNotEmpty) {
                                  slugController.text = val.toLowerCase()
                                      .replaceAll(' ', '-')
                                      .replaceAll(RegExp(r'[^a-z0-9-]'), '');
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: slugController,
                              decoration: const InputDecoration(
                                labelText: 'URL (Slug)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(LucideIcons.link),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Template Selector
                      StatefulBuilder(
                        builder: (context, setStateLocal) => DropdownButtonFormField<String>(
                          value: selectedTemplate,
                          decoration: const InputDecoration(
                            labelText: '🎨 Sayfa Şablonu',
                            border: OutlineInputBorder(),
                          ),
                          items: templates.entries.map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          )).toList(),
                          onChanged: (val) => setStateLocal(() => selectedTemplate = val ?? 'fullwidth'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Content with Markdown Editor
                      const Text('📄 İçerik', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      _SimpleMdEditor(controller: contentController),
                      const SizedBox(height: 16),
                      
                      // Publish switch
                      StatefulBuilder(builder: (context, setStateLocal) {
                        return SwitchListTile(
                          title: const Text('Yayınla'),
                          subtitle: Text(isPublished ? 'Sayfa yayında' : 'Sayfa taslak olarak kaydedilecek'),
                          value: isPublished,
                          onChanged: (val) => setStateLocal(() => isPublished = val),
                          contentPadding: EdgeInsets.zero,
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('İptal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    icon: const Icon(LucideIcons.save),
                    label: const Text('Kaydet'),
                    onPressed: () async {
                      if (titleController.text.isNotEmpty && slugController.text.isNotEmpty) {
                        final data = {
                          'title': titleController.text,
                          'slug': slugController.text,
                          'content_html': contentController.text,
                          'template': selectedTemplate,
                          'is_published': isPublished,
                        };
                        
                        try {
                          Navigator.pop(context);
                          if (page == null) {
                            await _cmsRepo.createPage(data);
                          } else {
                            await _cmsRepo.updatePage(page.id, data);
                          }
                          _loadPages();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('✅ Kaydedildi'), backgroundColor: Colors.green),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deletePage(StorePage page) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sil'),
        content: Text('${page.title} silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hayır')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Evet', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _cmsRepo.deletePage(page.id);
      _loadPages();
    }
  }

  // Template display helper
  String _getTemplateLabel(String template) {
    switch (template) {
      case 'fullwidth': return '📄 Tam Genişlik';
      case 'minimal': return '📝 Minimal';
      case 'sidebar': return '📚 Kenar Çubuklu';
      case 'landing': return '🚀 Landing';
      default: return '📄 Tam Genişlik';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showEditor(),
          child: const Icon(LucideIcons.plus),
        ),
        body: _isLoading 
            ? const Center(child: CircularProgressIndicator()) 
            : _pages.isEmpty 
              ? const Center(child: Text('Henüz sayfa oluşturulmadı.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(LucideIcons.fileText),
                        title: Text(page.title),
                        subtitle: Text('/${page.slug} • ${_getTemplateLabel(page.template)} • ${page.isPublished ? "Yayında" : "Taslak"}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(LucideIcons.edit, size: 20), onPressed: () => _showEditor(page: page)),
                            IconButton(icon: const Icon(LucideIcons.trash2, size: 20, color: Colors.red), onPressed: () => _deletePage(page)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// Simple Markdown Editor for Page Content
class _SimpleMdEditor extends StatefulWidget {
  final TextEditingController controller;
  const _SimpleMdEditor({required this.controller});

  @override
  State<_SimpleMdEditor> createState() => _SimpleMdEditorState();
}

class _SimpleMdEditorState extends State<_SimpleMdEditor> {
  void _insert(String prefix, [String suffix = '']) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    final position = selection.isValid ? selection.start : text.length;
    final newText = text.substring(0, position) + prefix + suffix + text.substring(position);
    widget.controller.text = newText;
    widget.controller.selection = TextSelection.collapsed(offset: position + prefix.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Toolbar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
            ),
            child: Wrap(
              spacing: 4,
              children: [
                _ToolBtn(icon: Icons.format_bold, tooltip: 'Kalın', onTap: () => _insert('**', '**')),
                _ToolBtn(icon: Icons.format_italic, tooltip: 'İtalik', onTap: () => _insert('*', '*')),
                _ToolBtn(icon: Icons.title, tooltip: 'Başlık', onTap: () => _insert('\n## ')),
                _ToolBtn(icon: Icons.format_list_bulleted, tooltip: 'Liste', onTap: () => _insert('\n- ')),
                _ToolBtn(icon: Icons.link, tooltip: 'Link', onTap: () => _insert('[', '](https://)')),
                _ToolBtn(icon: Icons.horizontal_rule, tooltip: 'Çizgi', onTap: () => _insert('\n\n---\n\n')),
              ],
            ),
          ),
          // TextField
          SizedBox(
            height: 300,
            child: TextField(
              controller: widget.controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(12),
                hintText: 'Markdown formatında yazın...',
              ),
            ),
          ),
          // Hint
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '💡 **kalın**, *italik*, ## Başlık, - liste, [link](url)',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _ToolBtn({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: Colors.grey.shade700),
        ),
      ),
    );
  }
}

