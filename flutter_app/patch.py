import re

with open('/Users/ranesh/DocExpress/flutter_app/lib/screens/home/home_screen.dart', 'r') as f:
    content = f.read()

# 1. Imports
if "import 'dart:async';" not in content:
    content = content.replace("import 'dart:io';", "import 'dart:io';\nimport 'dart:async';\nimport 'package:flutter_animate/flutter_animate.dart';\nimport 'package:flutter_slidable/flutter_slidable.dart';")

# 2. State + debounce
if "Timer? _debounceTimer;" not in content:
    content = content.replace("String _searchFilter = '';", """String _searchFilter = '';
  Timer? _debounceTimer;

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _searchFilter = query);
    });
  }

  Future<void> _deleteFile(FileModel file) async {
    final ok = await ref.read(filesListProvider.notifier).deleteFile(file.id);
    if (!mounted) return;
    _showSnackBar(ok ? 'Deleted ${file.originalName}' : 'Failed to delete', isSuccess: ok);
  }

  void _shareFile(FileModel file) {
    Share.shareXFiles([XFile(file.localPath ?? file.storagePath)], text: file.originalName);
  }""")

# 3. Dispose
if "_debounceTimer?.cancel();" not in content:
    content = content.replace("void dispose() {", "void dispose() {\n    _debounceTimer?.cancel();")

# 4. Search Bar onChanged
search_bar_old = """                            child: InstrumentSearchBar(
                              controller: _searchController,
                              hintText: ref.tr('search_hint'),
                              onChanged: (val) {
                                setState(() {
                                  _searchFilter = val.trim().toLowerCase();
                                });
                              },
                            ),"""
search_bar_new = """                            child: InstrumentSearchBar(
                              controller: _searchController,
                              hintText: ref.tr('search_hint'),
                              onChanged: _onSearchChanged,
                            ),"""
content = content.replace(search_bar_old, search_bar_new)

# 5. Metric cards animation + Top border
metric_cards_old = """                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('storage_used'),
                              value: _formatBytes(totalStorageBytes),
                              icon: Icons.sd_storage_outlined,
                              color: isDark ? Tone.darkTypePdf : Tone.typePdf,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('total_files'),
                              value: '${filesState.files.length} ${ref.tr('items')}',
                              icon: Icons.folder_outlined,
                              color: isDark ? Tone.darkTypeDoc : Tone.typeDoc,
                              isDark: isDark,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('notes'),
                              value: '${notesState.notes.length} ${ref.tr('saved')}',
                              icon: Icons.edit_note_rounded,
                              color: isDark ? Tone.darkTypeXls : Tone.typeXls,
                              isDark: isDark,
                            ),
                          ),
                        ],"""
metric_cards_new = """                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('storage_used'),
                              value: _formatBytes(totalStorageBytes),
                              icon: Icons.sd_storage_outlined,
                              color: isDark ? Tone.darkTypePdf : Tone.typePdf,
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 0), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('total_files'),
                              value: '${filesState.files.length} ${ref.tr('items')}',
                              icon: Icons.folder_outlined,
                              color: isDark ? Tone.darkTypeDoc : Tone.typeDoc,
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 60), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildMetricCard(
                              label: ref.tr('notes'),
                              value: '${notesState.notes.length} ${ref.tr('saved')}',
                              icon: Icons.edit_note_rounded,
                              color: isDark ? Tone.darkTypeXls : Tone.typeXls,
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 120), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                        ],"""
content = content.replace(metric_cards_old, metric_cards_new)

border_all_old = """        border: Border.all(
          color: isDark ? Tone.darkLine : Tone.line,
          width: 0.8,
        ),"""
border_all_new = """        border: Border(
          top: BorderSide(color: color, width: 2),
          bottom: BorderSide(color: isDark ? Tone.darkLine : Tone.line, width: 0.8),
          left: BorderSide(color: isDark ? Tone.darkLine : Tone.line, width: 0.8),
          right: BorderSide(color: isDark ? Tone.darkLine : Tone.line, width: 0.8),
        ),"""
content = content.replace(border_all_old, border_all_new)


# 6. Slidable wrap
slidable_old = """        return InkWell(
          onTap: () async {
            if (file.storagePath.isNotEmpty && await File(file.storagePath).exists()) {
              await OpenFilex.open(file.storagePath);
            } else {
              _showSnackBar('File location not found on device', isSuccess: false);
            }
          },
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: Row("""
slidable_new = """        return Slidable(
          key: ValueKey(file.id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.28,
            children: [
              SlidableAction(
                onPressed: (_) => _deleteFile(file),
                backgroundColor: Tone.danger,
                foregroundColor: Colors.white,
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                borderRadius: BorderRadius.circular(kRadius),
              ),
            ],
          ),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.28,
            children: [
              SlidableAction(
                onPressed: (_) => _shareFile(file),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                icon: Icons.share_outlined,
                label: 'Share',
                borderRadius: BorderRadius.circular(kRadius),
              ),
            ],
          ),
          child: InkWell(
          onTap: () async {
            if (file.storagePath.isNotEmpty && await File(file.storagePath).exists()) {
              await OpenFilex.open(file.storagePath);
            } else {
              _showSnackBar('File location not found on device', isSuccess: false);
            }
          },
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: Row("""
content = content.replace(slidable_old, slidable_new)

with open('/Users/ranesh/DocExpress/flutter_app/lib/screens/home/home_screen.dart', 'w') as f:
    f.write(content)

