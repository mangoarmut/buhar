import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import '../../models/cms.dart';
import '../../repositories/cms_repository.dart';
import '../../widgets/admin_layout.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final _cmsRepo = CmsRepository();
  List<BlogPost> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      final posts = await _cmsRepo.getBlogPosts();
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _showEditor({BlogPost? post}) async {
    final titleController = TextEditingController(text: post?.title);
    final slugController = TextEditingController(text: post?.slug);
    final excerptController = TextEditingController(text: post?.excerpt);
    final imageController = TextEditingController(text: post?.coverImage);
    final HtmlEditorController controller = HtmlEditorController();
    
    // Initial Content
    String initialContent = post?.contentHtml ?? '';
    bool isPublished = post?.isPublished ?? false;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(post == null ? 'Yeni Yazı' : 'Yazıyı Düzenle'),
        content: SizedBox(
          width: 900,
          height: 700,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Başlık', border: OutlineInputBorder()),
                  onChanged: (val) {
                    if (post == null && val.isNotEmpty) {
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
                TextField(
                  controller: excerptController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Özet', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Kapak Resmi URL', border: OutlineInputBorder(), prefixIcon: Icon(LucideIcons.image)),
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
                      hint: 'İçeriği buraya yazın...',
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
                  'excerpt': excerptController.text,
                  'content_html': content,
                  'cover_image': imageController.text,
                  'is_published': isPublished,
                  if (isPublished && post?.publishedAt == null) 'published_at': DateTime.now().toIso8601String(),
                };
                
                try {
                  Navigator.pop(context);
                  if (post == null) {
                    await _cmsRepo.createBlogPost(data);
                  } else {
                    await _cmsRepo.updateBlogPost(post.id, data);
                  }
                  _loadPosts();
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

  Future<void> _deletePost(BlogPost post) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sil'),
        content: Text('${post.title} silinsin mi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hayır')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Evet', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await _cmsRepo.deleteBlogPost(post.id);
      _loadPosts();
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
            : _posts.isEmpty 
              ? const Center(child: Text('Henüz yazı oluşturulmadı.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _posts.length,
                  itemBuilder: (context, index) {
                    final post = _posts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                          child: post.coverImage != null && post.coverImage!.isNotEmpty
                              ?  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(post.coverImage!, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(LucideIcons.image)))
                              : const Icon(LucideIcons.fileText),
                        ),
                        title: Text(post.title),
                        subtitle: Text('${post.excerpt ?? ''}\n${post.isPublished ? "Yayında" : "Taslak"} • ${post.createdAt}'), // Fix: created_at needs to be formatted ideally
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(LucideIcons.edit, size: 20), onPressed: () => _showEditor(post: post)),
                            IconButton(icon: const Icon(LucideIcons.trash2, size: 20, color: Colors.red), onPressed: () => _deletePost(post)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
