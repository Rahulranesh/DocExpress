import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/premium_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/instrument_widgets.dart';

class PdfReorderScreen extends ConsumerStatefulWidget {
  const PdfReorderScreen({super.key});

  @override
  ConsumerState<PdfReorderScreen> createState() => _PdfReorderScreenState();
}

class _PdfReorderScreenState extends ConsumerState<PdfReorderScreen> {
  String? _selectedFilePath;
  String? _selectedFileName;
  bool _isLoading = false;
  bool _isProcessing = false;
  List<_PdfPage> _pages = [];

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFilePath = result.files.first.path;
          _selectedFileName = result.files.first.name;
          _isLoading = true;
        });

        await _loadPdfPages();
      }
    } catch (e) {
      _showSnackBar('Failed to pick PDF: $e', isSuccess: false);
    }
  }

  Future<void> _loadPdfPages() async {
    await Future.delayed(const Duration(milliseconds: 600));

    const pageCount = 8;
    setState(() {
      _pages = List.generate(
        pageCount,
        (index) => _PdfPage(
          originalIndex: index,
          currentIndex: index,
          pageNumber: index + 1,
        ),
      );
      _isLoading = false;
    });
  }

  void _reorderPages(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _pages.removeAt(oldIndex);
      _pages.insert(newIndex, item);

      for (int i = 0; i < _pages.length; i++) {
        _pages[i] = _pages[i].copyWith(currentIndex: i);
      }
    });
  }

  void _resetOrder() {
    setState(() {
      _pages.sort((a, b) => a.originalIndex.compareTo(b.originalIndex));
      for (int i = 0; i < _pages.length; i++) {
        _pages[i] = _pages[i].copyWith(currentIndex: i);
      }
    });
  }

  void _reverseOrder() {
    setState(() {
      _pages = _pages.reversed.toList();
      for (int i = 0; i < _pages.length; i++) {
        _pages[i] = _pages[i].copyWith(currentIndex: i);
      }
    });
  }

  Future<void> _savePdf() async {
    if (_selectedFilePath == null || _pages.isEmpty) {
      _showSnackBar('Please select a PDF first', isSuccess: false);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'reorder', onSuccess: () {});
    if (!allowed) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final filesRepo = ref.read(filesRepositoryProvider);
      final conversionRepo = ref.read(conversionRepositoryProvider);

      final file = File(_selectedFilePath!);
      final uploadedFile = await filesRepo.uploadFile(file);

      final pageOrder = _pages.map((p) => p.originalIndex + 1).toList();
      await conversionRepo.reorderPdfPages(
        fileId: uploadedFile.id,
        pageOrder: pageOrder,
      );

      _showSnackBar('PDF pages reordering started!', isSuccess: true);

      if (mounted) {
        context.go('/files');
      }
    } on Exception catch (e) {
      _showSnackBar('Failed to reorder PDF: ${_getErrorMessage(e)}',
          isSuccess: false);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  String _getErrorMessage(dynamic error) {
    if (error.toString().contains('No internet')) {
      return 'No internet connection. Please check your network.';
    }
    if (error.toString().contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    return error
        .toString()
        .replaceAll('Exception: ', '')
        .replaceAll('ApiException: ', '');
  }

  void _showSnackBar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? AppTheme.successColor : Tone.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: ref.tr('tool_reorder'),
        actions: [
          if (_pages.isNotEmpty)
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: ink2Color,
                size: 20,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'reset':
                    _resetOrder();
                    break;
                  case 'reverse':
                    _reverseOrder();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'reset',
                  child: Row(
                    children: [
                      Icon(Icons.restore_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Reset Order'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'reverse',
                  child: Row(
                    children: [
                      Icon(Icons.swap_vert_rounded, size: 18),
                      SizedBox(width: 10),
                      Text('Reverse Order'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoCard(theme, isDark),
            const SizedBox(height: 16),
            Expanded(
              child: _buildContent(theme, isDark),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          _pages.isNotEmpty ? _buildBottomBar(theme, isDark) : null,
    );
  }

  Widget _buildInfoCard(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const TypeMark(extension: 'pdf', isDense: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PDF Page Organizer',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Drag and drop pages to rearrange their sequence.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ink2Color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(ThemeData theme, bool isDark) {
    if (_selectedFilePath == null) {
      return _buildEmptyState(theme, isDark);
    }

    if (_isLoading) {
      return _buildLoadingState(theme, isDark);
    }

    return _buildPagesList(theme, isDark);
  }

  Widget _buildEmptyState(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: lineStrong, width: 1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Tone.signal.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.picture_as_pdf_rounded,
                size: 40,
                color: Tone.signal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select a PDF Document',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a PDF file to reorder its pages',
              style: TextStyle(
                fontSize: 13,
                color: ink2Color,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Select PDF',
              icon: Icons.folder_open_rounded,
              onPressed: _pickPdf,
              isExpanded: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme, bool isDark) {
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Tone.signal,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading PDF pages...',
            style: TextStyle(
              fontSize: 13.5,
              color: ink2Color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagesList(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  const TypeMark(extension: 'pdf', isDense: true),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedFileName ?? '',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: inkColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _pickPdf,
              child: Text(
                'Change',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Tone.signal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${_pages.length} pages • Press & drag to reorder',
          style: TextStyle(
            fontSize: 12,
            color: ink2Color,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ReorderableListView.builder(
            itemCount: _pages.length,
            onReorder: _reorderPages,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Container(
                key: ValueKey('page_${index}_${page.originalIndex}'),
                margin: const EdgeInsets.only(bottom: 8),
                child: _PageItem(
                  page: page,
                  index: index,
                  isDark: isDark,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final dividerColor = isDark ? Tone.darkLine : Tone.line;

    bool hasChanges = false;
    for (int i = 0; i < _pages.length; i++) {
      if (_pages[i].originalIndex != i) {
        hasChanges = true;
        break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: dividerColor, width: 1.0)),
      ),
      child: SafeArea(
        child: PrimaryButton(
          text: 'Save Reordered PDF',
          icon: Icons.save_rounded,
          isLoading: _isProcessing,
          onPressed: hasChanges ? _savePdf : null,
        ),
      ),
    );
  }
}

class _PdfPage {
  final int originalIndex;
  final int currentIndex;
  final int pageNumber;

  const _PdfPage({
    required this.originalIndex,
    required this.currentIndex,
    required this.pageNumber,
  });

  _PdfPage copyWith({
    int? originalIndex,
    int? currentIndex,
    int? pageNumber,
  }) {
    return _PdfPage(
      originalIndex: originalIndex ?? this.originalIndex,
      currentIndex: currentIndex ?? this.currentIndex,
      pageNumber: pageNumber ?? this.pageNumber,
    );
  }
}

class _PageItem extends StatelessWidget {
  final _PdfPage page;
  final int index;
  final bool isDark;

  const _PageItem({
    required this.page,
    required this.index,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final hasChanged = page.originalIndex != index;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.drag_handle_rounded,
                size: 20,
                color: ink2Color,
              ),
              const SizedBox(width: 12),
              TypeMark(extension: 'pdf', isDense: true, icon: Icons.article_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Page ${page.pageNumber}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasChanged
                          ? 'Moved from position ${page.originalIndex + 1}'
                          : 'Original position',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: hasChanged ? Tone.signal : ink2Color,
                        fontWeight: hasChanged ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: hasChanged
                      ? Tone.signal.withOpacity(0.1)
                      : (isDark ? Tone.darkCanvas : Tone.canvas),
                  borderRadius: BorderRadius.circular(3),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: hasChanged ? Tone.signal : ink2Color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
