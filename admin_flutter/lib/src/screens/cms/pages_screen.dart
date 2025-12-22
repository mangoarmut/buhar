import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:html_editor_enhanced/html_editor.dart';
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
    // Simple Editor Dialog
    final titleController = TextEditingController(text: page?.title);
    final slugController = TextEditingController(text: page?.slug);
    final HtmlEditorController controller = HtmlEditorController();
    
    // Initial content
    String initialContent = page?.contentHtml ?? '';
    bool isPublished = page?.isPublished ?? false;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(page == null ? 'Yeni Sayfa' : 'Sayfayı Düzenle'),
        content: SizedBox(
          width: 900,
          height: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Başlık', border: OutlineInputBorder()),
                  onChanged: (val) {
                    // Auto-slug
                    if (page == null && val.isNotEmpty) {
                       // Simple slugify
                       slugController.text = val.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: slugController,
                  decoration: const InputDecoration(labelText: 'URL (Slug)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                const Text('İçerik', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Container(
                  height: 400,
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                  child: HtmlEditor(
                    controller: controller,
                    htmlEditorOptions: HtmlEditorOptions(
                      hint: 'Sayfa içeriğini buraya yazın...',
                      initialText: initialContent,
                    ),
                    htmlToolbarOptions: const HtmlToolbarOptions(
                      toolbarPosition: ToolbarPosition.aboveEditor,
                      toolbarType: ToolbarType.nativeScrollable,
                    ),
                    otherOptions: const OtherOptions(height: 400),
                  ),
                ),
                const SizedBox(height: 16),
                StatefulBuilder(builder: (context, setState) {
                  return SwitchListTile(
                    title: const Text('Yayınla'),
                    value: isPublished,
                    onChanged: (val) => setState(() => isPublished = val),
                  );
                }),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty && slugController.text.isNotEmpty) {
                final content = await controller.getText();
                final data = {
                  'title': titleController.text,
                  'slug': slugController.text,
                  'content_html': content,
                  'is_published': isPublished,
                };
                
                try {
                  Navigator.pop(context); // Close dialog
                  if (page == null) {
                    await _cmsRepo.createPage(data);
                  } else {
                    await _cmsRepo.updatePage(page.id, data);
                  }
                  _loadPages();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kaydedildi')));
                } catch (e) {
                   if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                }
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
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
                        subtitle: Text('/${page.slug} • ${page.isPublished ? "Yayında" : "Taslak"}'),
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
