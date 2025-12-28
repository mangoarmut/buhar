import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../theme/theme_provider.dart';

/// A simple Markdown editor with toolbar and live preview.
/// Used for editing legal texts (privacy policy, terms, etc.)
class MarkdownEditor extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;

  const MarkdownEditor({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
  });

  @override
  State<MarkdownEditor> createState() => _MarkdownEditorState();
}

class _MarkdownEditorState extends State<MarkdownEditor> {
  bool _showPreview = false;

  void _insertMarkdown(String prefix, [String suffix = '']) {
    final text = widget.controller.text;
    final selection = widget.controller.selection;
    
    if (selection.isValid && selection.start != selection.end) {
      // Wrap selected text
      final selectedText = text.substring(selection.start, selection.end);
      final newText = text.replaceRange(
        selection.start,
        selection.end,
        '$prefix$selectedText$suffix',
      );
      widget.controller.text = newText;
      widget.controller.selection = TextSelection.collapsed(
        offset: selection.start + prefix.length + selectedText.length + suffix.length,
      );
    } else {
      // Insert at cursor
      final position = selection.isValid ? selection.start : text.length;
      final newText = text.substring(0, position) + prefix + suffix + text.substring(position);
      widget.controller.text = newText;
      widget.controller.selection = TextSelection.collapsed(
        offset: position + prefix.length,
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Label & Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showPreview = false),
                  icon: Icon(Icons.edit, size: 16, color: !_showPreview ? AppColors.primary : Colors.grey),
                  label: Text('Düzenle', style: TextStyle(color: !_showPreview ? AppColors.primary : Colors.grey)),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _showPreview = true),
                  icon: Icon(Icons.visibility, size: 16, color: _showPreview ? AppColors.primary : Colors.grey),
                  label: Text('Önizle', style: TextStyle(color: _showPreview ? AppColors.primary : Colors.grey)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        
        // Editor or Preview
        if (!_showPreview) ...[
          // Toolbar
          Container(
            decoration: BoxDecoration(
              color: AppColors.slate100,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              border: Border.all(color: AppColors.slate200),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _ToolButton(
                    icon: Icons.format_bold,
                    tooltip: 'Kalın',
                    onTap: () => _insertMarkdown('**', '**'),
                  ),
                  _ToolButton(
                    icon: Icons.format_italic,
                    tooltip: 'İtalik',
                    onTap: () => _insertMarkdown('*', '*'),
                  ),
                  const VerticalDivider(width: 1),
                  _ToolButton(
                    icon: Icons.title,
                    tooltip: 'Başlık 1',
                    onTap: () => _insertMarkdown('\n# '),
                  ),
                  _ToolButton(
                    icon: Icons.format_size,
                    tooltip: 'Başlık 2',
                    onTap: () => _insertMarkdown('\n## '),
                  ),
                  const VerticalDivider(width: 1),
                  _ToolButton(
                    icon: Icons.format_list_bulleted,
                    tooltip: 'Liste',
                    onTap: () => _insertMarkdown('\n- '),
                  ),
                  _ToolButton(
                    icon: Icons.format_list_numbered,
                    tooltip: 'Numaralı Liste',
                    onTap: () => _insertMarkdown('\n1. '),
                  ),
                  const VerticalDivider(width: 1),
                  _ToolButton(
                    icon: Icons.link,
                    tooltip: 'Bağlantı',
                    onTap: () => _insertMarkdown('[', '](https://)'),
                  ),
                  _ToolButton(
                    icon: Icons.horizontal_rule,
                    tooltip: 'Yatay Çizgi',
                    onTap: () => _insertMarkdown('\n\n---\n\n'),
                  ),
                ],
              ),
            ),
          ),
          // Text Field
          Container(
            height: 300,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.slate200),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
            ),
            child: TextField(
              controller: widget.controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: widget.hint ?? 'Markdown formatında yazabilirsiniz...',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
              ),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '💡 Markdown destekli: **kalın**, *italik*, # Başlık, - Liste',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ] else ...[
          // Preview
          Container(
            height: 300,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.slate200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: widget.controller.text.isEmpty
                ? Center(
                    child: Text(
                      'Henüz içerik yok',
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  )
                : Markdown(
                    data: widget.controller.text,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet(
                      h1: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      h2: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      h3: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      p: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: AppColors.slate600),
        ),
      ),
    );
  }
}
