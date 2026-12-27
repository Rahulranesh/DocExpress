import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/premium_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/instrument_widgets.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final String? noteId;
  const NoteEditorScreen({super.key, this.noteId});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _tagsController;
  final FocusNode _contentFocus = FocusNode();
  bool _isPinned = false;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isExporting = false;

  bool get _isEditing => widget.noteId != null;

  int get _wordCount {
    final t = _contentController.text.trim();
    if (t.isEmpty) return 0;
    return t.split(RegExp(r'\s+')).length;
  }

  int get _charCount => _contentController.text.length;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _tagsController = TextEditingController();
    _contentController.addListener(() => setState(() {}));
    if (_isEditing) _loadNote();
  }

  Future<void> _loadNote() async {
    setState(() => _isLoading = true);
    try {
      final note = await ref.read(notesRepositoryProvider).getNote(widget.noteId!);
      _titleController.text = note.title;
      _tagsController.text = note.tags.join(', ');
      _isPinned = note.pinned;
      // Try to decode JSON stored content, else use as plain text
      try {
        final decoded = jsonDecode(note.content);
        if (decoded is List) {
          // was quill delta — extract plain text ops
          final buf = StringBuffer();
          for (final op in decoded) {
            if (op is Map && op['insert'] is String) buf.write(op['insert']);
          }
          _contentController.text = buf.toString().trimRight();
        } else {
          _contentController.text = note.content;
        }
      } catch (_) {
        _contentController.text = note.content;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load note: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  // ── Inline formatting helpers ──────────────────────────────────────────────
  void _wrapSelection(String syntax) {
    final ctrl = _contentController;
    final sel = ctrl.selection;
    if (!sel.isValid) return;
    final text = ctrl.text;
    final before = text.substring(0, sel.start);
    final selected = text.substring(sel.start, sel.end);
    final after = text.substring(sel.end);
    final newText = '$before$syntax$selected$syntax$after';
    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: sel.start + syntax.length,
        extentOffset: sel.end + syntax.length,
      ),
    );
  }

  void _insertAtLineStart(String prefix) {
    final ctrl = _contentController;
    final sel = ctrl.selection;
    if (!sel.isValid) return;
    final text = ctrl.text;
    final lineStart = text.lastIndexOf('\n', sel.start - 1) + 1;
    final newText = text.substring(0, lineStart) + prefix + text.substring(lineStart);
    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: sel.start + prefix.length),
    );
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    if (!_isEditing) {
      final allowed = context.checkAndEnforceUsage(ref, 'note', onSuccess: () {});
      if (!allowed) return;
    }

    setState(() => _isSaving = true);
    try {
      final content = _contentController.text;
      final tags = _tagsController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      if (_isEditing) {
        await ref.read(notesListProvider.notifier).updateNote(
              id: widget.noteId!,
              title: title,
              content: content,
              tags: tags,
              pinned: _isPinned,
            );
      } else {
        final note = await ref.read(notesListProvider.notifier).createNote(
              title: title,
              content: content,
              tags: tags,
              pinned: _isPinned,
            );
        if (note == null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to create note')),
          );
          setState(() => _isSaving = false);
          return;
        }
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Export PDF ─────────────────────────────────────────────────────────────
  Future<void> _exportToPdf() async {
    final title = _titleController.text.trim().isEmpty
        ? 'Untitled Note'
        : _titleController.text.trim();
    final plainText = _contentController.text;

    setState(() => _isExporting = true);
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (ctx) => [
            pw.Text(title,
                style: pw.TextStyle(
                    fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            pw.Divider(),
            pw.SizedBox(height: 12),
            pw.Text(plainText,
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 4)),
          ],
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          '${title.replaceAll(RegExp(r'[^\w]'), '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      await ref.read(filesListProvider.notifier).uploadFile(file);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported as $fileName'),
            backgroundColor: Tone.ok,
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Export failed: $e'),
              backgroundColor: Tone.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ref.watch(colorPaletteProvider);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final dividerColor = isDark ? Tone.darkLine : Tone.line;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: _isEditing ? ref.tr('tool_note') : ref.tr('new_note_btn'),
        actions: [
          // Export PDF
          IconButton(
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.picture_as_pdf_outlined, size: 20),
            onPressed: _isExporting ? null : _exportToPdf,
            tooltip: 'Export as PDF',
          ),
          // Pin
          IconButton(
            icon: Icon(
              _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: _isPinned ? primaryColor : null,
              size: 20,
            ),
            onPressed: () => setState(() => _isPinned = !_isPinned),
            tooltip: _isPinned ? 'Unpin' : 'Pin note',
          ),
          // Save
          GestureDetector(
            onTap: _isSaving ? null : _saveNote,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(
                      ref.tr('save_changes'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: primaryColor,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Title
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(kGutter, kPad, kGutter, 0),
                  child: TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: ref.tr('untitled_note'),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintStyle: TextStyle(color: ink3Color),
                    ),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: inkColor,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                // Tags
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: kGutter),
                  child: TextField(
                    controller: _tagsController,
                    decoration: InputDecoration(
                      hintText: 'Tags: work, personal...',
                      prefixIcon:
                          Icon(Icons.tag, size: 14, color: ink3Color),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintStyle:
                          TextStyle(color: ink3Color, fontSize: 12),
                    ),
                    style: TextStyle(fontSize: 12, color: ink3Color),
                  ),
                ),

                Divider(height: 1, color: dividerColor),

                // ── Formatting toolbar ─────────────────────────────────
                Container(
                  height: 44,
                  color: surfaceColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: kPad - 4),
                  child: Row(
                    children: [
                      _FmtBtn(
                          icon: Icons.format_bold,
                          tooltip: 'Bold',
                          onTap: () => _wrapSelection('**')),
                      _FmtBtn(
                          icon: Icons.format_italic,
                          tooltip: 'Italic',
                          onTap: () => _wrapSelection('_')),
                      _FmtBtn(
                          icon: Icons.format_underline,
                          tooltip: 'Underline',
                          onTap: () => _wrapSelection('__')),
                      _FmtBtn(
                          icon: Icons.format_strikethrough,
                          tooltip: 'Strikethrough',
                          onTap: () => _wrapSelection('~~')),
                      const _FmtDivider(),
                      _FmtBtn(
                          icon: Icons.format_list_bulleted,
                          tooltip: 'Bullet list',
                          onTap: () => _insertAtLineStart('• ')),
                      _FmtBtn(
                          icon: Icons.format_list_numbered,
                          tooltip: 'Numbered list',
                          onTap: () => _insertAtLineStart('1. ')),
                      _FmtBtn(
                          icon: Icons.title,
                          tooltip: 'Heading',
                          onTap: () => _insertAtLineStart('## ')),
                      _FmtBtn(
                          icon: Icons.format_quote,
                          tooltip: 'Quote',
                          onTap: () => _insertAtLineStart('> ')),
                    ],
                  ),
                ),

                Divider(height: 1, color: dividerColor),

                // ── Content editor ─────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kGutter),
                    child: TextField(
                      controller: _contentController,
                      focusNode: _contentFocus,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      keyboardType: TextInputType.multiline,
                      autofocus: !_isEditing,
                      decoration: InputDecoration(
                        hintText: 'Start writing...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintStyle: TextStyle(color: ink3Color),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: kPad),
                      ),
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.65,
                        color: inkColor,
                      ),
                    ),
                  ),
                ),

                // ── Word / char count footer ───────────────────────────
                Container(
                  color: surfaceColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: kGutter, vertical: 8),
                  child: Row(
                    children: [
                      Text('$_wordCount words',
                          style:
                              TextStyle(fontSize: 11, color: ink3Color)),
                      const SizedBox(width: 12),
                      Text('$_charCount chars',
                          style:
                              TextStyle(fontSize: 11, color: ink3Color)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ── Mini toolbar button ───────────────────────────────────────────────────────
class _FmtBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _FmtBtn(
      {required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).brightness == Brightness.dark
        ? Tone.darkInk2
        : Tone.ink2;
    return IconButton(
      icon: Icon(icon, size: 18, color: color),
      onPressed: onTap,
      tooltip: tooltip,
      splashRadius: 18,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const EdgeInsets.all(6),
    );
  }
}

class _FmtDivider extends StatelessWidget {
  const _FmtDivider();
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: isDark ? Tone.darkLine : Tone.line,
    );
  }
}
