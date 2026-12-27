import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../services/permission_service.dart';
import '../../services/storage_paths.dart';
import '../../services/media_scanner_service.dart';
import '../../widgets/instrument_widgets.dart';

class FilesScreen extends ConsumerStatefulWidget {
  const FilesScreen({super.key});

  @override
  ConsumerState<FilesScreen> createState() => _FilesScreenState();
}

enum _SortMode { nameAsc, dateNewest, dateOldest, sizeLargest, sizeSmallest }

class _FilesScreenState extends ConsumerState<FilesScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;
  String _searchQuery = '';
  int _selectedTypeIndex = 0;
  bool _isGridView = false;
  bool _hasLoadedOnce = false;
  static const String _gridPrefKey = 'files_grid_view';
  _SortMode _sortMode = _SortMode.dateNewest;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _isGridView = prefs.getBool(_gridPrefKey) ?? false);
    });
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasLoadedOnce) {
        _loadFiles();
        _hasLoadedOnce = true;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFiles() async {
    await ref.read(filesListProvider.notifier).loadFiles(refresh: true);
  }

  Future<void> _uploadFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );

      if (result != null && result.files.isNotEmpty) {
        int successCount = 0;
        for (final file in result.files) {
          if (file.path != null) {
            final fileModel = await ref
                .read(filesListProvider.notifier)
                .uploadFile(File(file.path!));
            if (fileModel != null) {
              successCount++;
            }
          }
        }
        if (successCount > 0) {
          await ref.read(filesListProvider.notifier).loadFiles(refresh: true);
          if (mounted) {
            setState(() {});
            _showSnackBar(
              '$successCount file${successCount == 1 ? '' : 's'} uploaded successfully',
              isSuccess: true,
            );
          }
        } else {
          if (mounted) {
            _showSnackBar('Failed to save selected file(s)', isSuccess: false);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Failed to upload files: $e', isSuccess: false);
      }
    }
  }

  void _showSnackBar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? Tone.ok : Tone.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        margin: const EdgeInsets.all(kGutter),
      ),
    );
  }

  List<FileModel> _filterFiles(List<FileModel> files) {
    var filtered = files;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((f) =>
              f.originalName.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    switch (_selectedTypeIndex) {
      case 1: // PDF
        filtered = filtered.where((f) => f.isPdf).toList();
        break;
      case 2: // Images
        filtered = filtered.where((f) => f.isImage).toList();
        break;
      case 3: // Docs
        filtered = filtered.where((f) => f.isDocument).toList();
        break;
      case 4: // Sheets
        filtered = filtered
            .where((f) => f.mimeType.contains('excel') || f.mimeType.contains('sheet') || f.originalName.endsWith('.csv'))
            .toList();
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);
    final filesState = ref.watch(filesListProvider);

    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    final typeFilters = [
      ref.tr('tab_all'),
      'PDF',
      ref.tr('tab_media'),
      ref.tr('tab_documents'),
      'Sheets',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── App Bar Header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 8),
              child: Row(
                children: [
                  Text(
                    ref.tr('files_title'),
                    style: TextStyle(
                      fontSize: 27,
                      height: 30 / 27,
                      letterSpacing: -0.81,
                      fontWeight: FontWeight.w600,
                      color: inkColor,
                    ),
                  ),
                  const Spacer(),
                  // Toggle Grid / List
                  GestureDetector(
                    onTap: () async {
                      final newVal = !_isGridView;
                      setState(() => _isGridView = newVal);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool(_gridPrefKey, newVal);
                    },
                    child: Icon(
                      _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                      size: 20,
                      color: ink2Color,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Sort Sheet
                  GestureDetector(
                    onTap: _showSortSheet,
                    child: Icon(
                      Icons.sort_rounded,
                      size: 20,
                      color: ink2Color,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Upload button
                  GestureDetector(
                    onTap: _uploadFiles,
                    child: Icon(
                      Icons.add_rounded,
                      size: 22,
                      color: inkColor,
                    ),
                  ),
                ],
              ),
            ),

            // ── Search Bar ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kGutter, vertical: 6),
              child: InstrumentSearchBar(
                controller: _searchController,
                hintText: ref.tr('search_files_hint'),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),
            ),

            // ── Type Filter Chips ──────────────────────────────────────
            const SizedBox(height: 8),
            SizedBox(
              height: 28,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: kGutter),
                itemCount: typeFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  return InstrumentChip(
                    label: typeFilters[index],
                    isSelected: _selectedTypeIndex == index,
                    onTap: () {
                      setState(() {
                        _selectedTypeIndex = index;
                      });
                    },
                  );
                },
              ),
            ),

            // ── Scope Underline Tabs (All / Recent / Starred) ──────────
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kGutter),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: const EdgeInsets.only(right: 20),
                indicatorPadding: const EdgeInsets.only(bottom: 2),
                indicator: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: inkColor, width: 2.0),
                  ),
                ),
                labelColor: inkColor,
                unselectedLabelColor: ink3Color,
                labelStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.11,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.11,
                ),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: ref.tr('tab_all')),
                  Tab(text: ref.tr('recent_activity')),
                  Tab(text: ref.tr('tab_favorites')),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── File Content ───────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadFiles,
                color: inkColor,
                child: _buildFileContent(filesState, theme, isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileContent(FilesListState filesState, ThemeData theme, bool isDark) {
    if (filesState.isLoading && filesState.files.isEmpty) {
      return Center(child: CircularProgressIndicator(color: isDark ? Tone.darkInk : Tone.ink, strokeWidth: 2));
    }

    final filteredFiles = _filterFiles(filesState.files);
    final sortedFilteredFiles = _sortedFiles(filteredFiles);

    if (sortedFilteredFiles.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildFileListOrGrid(sortedFilteredFiles, isDark),
        _buildFileListOrGrid(
          [...sortedFilteredFiles]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
          isDark,
        ),
        _buildFileListOrGrid(
          sortedFilteredFiles.where((f) => f.isFavorite).toList(),
          isDark,
        ),
      ],
    );
  }

  Widget _buildFileListOrGrid(List<FileModel> files, bool isDark) {
    if (files.isEmpty) {
      return _buildEmptyState(isDark);
    }
    return _isGridView ? _buildGridView(files) : _buildListView(files, isDark);
  }

  Widget _buildGridView(List<FileModel> files) {
    return GridView.builder(
      padding: const EdgeInsets.all(kPad),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: kPad,
        crossAxisSpacing: kPad,
        childAspectRatio: 0.85,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) => _buildGridCard(files[index]),
    );
  }

  Widget _buildGridCard(FileModel file) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ext = file.originalName.contains('.') ? file.originalName.split('.').last : 'doc';
    final typeColor = Tone.fileTypeColor(ext, isDark);
    return GestureDetector(
      onTap: () => _openFile(file),
      onLongPress: () => _openFileOptions(file),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Tone.darkSurface : Tone.surface,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: isDark ? Tone.darkLine : Tone.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type colour header
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: typeColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(kRadius)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(kPad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TypeMark(extension: ext),
                    const SizedBox(height: 10),
                    Text(
                      file.originalName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Tone.darkInk : Tone.ink,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      _formatFileSize(file.size),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Tone.darkInk3 : Tone.ink3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(List<FileModel> files, bool isDark) {
    // List view inside ListGroup
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 80),
      child: ListGroup(
        children: files.map((file) {
          return InkWell(
            onTap: () => _openFileOptions(file),
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: kPad),
                child: Row(
                  children: [
                    TypeMark(extension: _getFileExt(file)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.originalName,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Tone.darkInk : Tone.ink,
                              letterSpacing: -0.11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${_formatFileSize(file.size)} • ${_formatDate(file.createdAt)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Tone.darkInk3 : Tone.ink3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (file.isFavorite)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: isDark ? Tone.darkSignal : Tone.signal,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final inkColor  = isDark ? Tone.darkInk : Tone.ink;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kGutter),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? Tone.darkSurface : Tone.surface,
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: isDark ? Tone.darkLineStrong : Tone.lineStrong, width: 1),
              ),
              child: Icon(Icons.folder_open_rounded, size: 22, color: ink3Color),
            ),
            const SizedBox(height: 12),
            Text(
              'No files match your selection',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: inkColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Upload files or run a tool to generate documents',
              style: TextStyle(fontSize: 11.5, color: ink3Color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Tone.darkSurface : Tone.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius * 2)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, kGutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Tone.darkLine : Tone.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Sort by', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...[
              (_SortMode.dateNewest, 'Date — Newest first', Icons.calendar_today_rounded),
              (_SortMode.dateOldest, 'Date — Oldest first', Icons.history_rounded),
              (_SortMode.nameAsc, 'Name — A to Z', Icons.sort_by_alpha_rounded),
              (_SortMode.sizeLargest, 'Size — Largest first', Icons.storage_rounded),
              (_SortMode.sizeSmallest, 'Size — Smallest first', Icons.compress_rounded),
            ].map((entry) {
              final mode = entry.$1;
              final label = entry.$2;
              final icon = entry.$3;
              final isActive = _sortMode == mode;
              return ListTile(
                leading: Icon(icon, size: 20, color: isActive ? Theme.of(context).colorScheme.primary : null),
                title: Text(label, style: TextStyle(fontWeight: isActive ? FontWeight.w700 : FontWeight.w400)),
                trailing: isActive ? Icon(Icons.check_rounded, color: Theme.of(context).colorScheme.primary, size: 18) : null,
                onTap: () {
                  setState(() => _sortMode = mode);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  List<FileModel> _sortedFiles(List<FileModel> files) {
    final sorted = List<FileModel>.from(files);
    switch (_sortMode) {
      case _SortMode.nameAsc:
        sorted.sort((a, b) => a.originalName.toLowerCase().compareTo(b.originalName.toLowerCase()));
      case _SortMode.dateNewest:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _SortMode.dateOldest:
        sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case _SortMode.sizeLargest:
        sorted.sort((a, b) => b.size.compareTo(a.size));
      case _SortMode.sizeSmallest:
        sorted.sort((a, b) => a.size.compareTo(b.size));
    }
    return sorted;
  }

  void _openFileOptions(FileModel file) {
    // Open preview or options sheet
    _showFileActions(file);
  }

  void _showFileActions(FileModel file) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor     = isDark ? Tone.darkInk : Tone.ink;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TypeMark(extension: _getFileExt(file)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        file.originalName,
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: inkColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListGroup(
                  children: [
                    _buildActionRow(Icons.open_in_new_rounded, 'Open', () {
                      Navigator.pop(context);
                      _openFile(file);
                    }, isDark),
                    _buildActionRow(Icons.download_rounded, 'Save to Downloads', () {
                      Navigator.pop(context);
                      _downloadFile(file);
                    }, isDark),
                    _buildActionRow(Icons.share_rounded, 'Share', () {
                      Navigator.pop(context);
                      _shareFile(file);
                    }, isDark),
                    _buildActionRow(
                      file.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                      file.isFavorite ? 'Remove from Starred' : 'Add to Starred',
                      () {
                        Navigator.pop(context);
                        _toggleFavorite(file);
                      },
                      isDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionRow(IconData icon, String label, VoidCallback onTap, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: kPad),
        child: Row(
          children: [
            Icon(icon, size: 18, color: inkColor),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontSize: 13.5, color: inkColor)),
          ],
        ),
      ),
    );
  }

  Future<void> _openFile(FileModel file) async {
    try {
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/${file.originalName}';
      await ref.read(filesRepositoryProvider).downloadFile(file.id, savePath);
      await OpenFilex.open(savePath);
    } catch (e) {
      _showSnackBar('Failed to open file: $e', isSuccess: false);
    }
  }

  Future<void> _downloadFile(FileModel file) async {
    try {
      await PermissionService.requestStoragePermission();
      final downloadsPath = await StoragePaths.getDownloadsPath();
      if (downloadsPath == null) return;
      final savePath = '$downloadsPath/${file.originalName}';
      await ref.read(filesRepositoryProvider).downloadFile(file.id, savePath);
      await MediaScannerService.scanFile(savePath, file.mimeType);
      _showSnackBar('Saved to Downloads', isSuccess: true);
    } catch (e) {
      _showSnackBar('Download failed: $e', isSuccess: false);
    }
  }

  Future<void> _shareFile(FileModel file) async {
    try {
      final dir = await getTemporaryDirectory();
      final savePath = '${dir.path}/${file.originalName}';
      await ref.read(filesRepositoryProvider).downloadFile(file.id, savePath);
      await Share.shareXFiles([XFile(savePath)]);
    } catch (e) {
      _showSnackBar('Share failed: $e', isSuccess: false);
    }
  }

  Future<void> _toggleFavorite(FileModel file) async {
    await ref.read(filesListProvider.notifier).toggleFavorite(file.id);
  }

  String _getFileExt(FileModel file) {
    if (file.originalName.contains('.')) {
      return file.originalName.split('.').last;
    }
    if (file.isPdf) return 'pdf';
    if (file.isImage) return 'img';
    if (file.isDocument) return 'doc';
    return 'doc';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Yesterday';
    }
    return DateFormat('d MMM').format(date);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

