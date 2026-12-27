import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../providers/premium_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/instrument_widgets.dart';
import '../../services/ad_counter_service.dart';

class PdfCompressScreen extends ConsumerStatefulWidget {
  const PdfCompressScreen({super.key});

  @override
  ConsumerState<PdfCompressScreen> createState() => _PdfCompressScreenState();
}

class _PdfCompressScreenState extends ConsumerState<PdfCompressScreen> {
  final List<_PdfFile> _selectedFiles = [];
  bool _isCompressing = false;
  double _progress = 0.0;
  String _compressionLevel = 'medium';
  bool _removeImages = false;
  bool _downsampleImages = true;
  int _imageQuality = 75;

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          for (final file in result.files) {
            if (file.path != null) {
              _selectedFiles.add(_PdfFile(
                path: file.path!,
                name: file.name,
                size: file.size,
              ));
            }
          }
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick files: $e', isSuccess: false);
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  void _clearAllFiles() {
    setState(() {
      _selectedFiles.clear();
    });
  }

  Future<void> _startCompression() async {
    if (_selectedFiles.isEmpty) {
      _showSnackBar('Please select at least one PDF', isSuccess: false);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'compress', onSuccess: () {});
    if (!allowed) return;

    setState(() {
      _isCompressing = true;
      _progress = 0.0;
    });

    try {
      final compressionRepo = ref.read(compressionRepositoryProvider);
      int successCount = 0;

      for (int i = 0; i < _selectedFiles.length; i++) {
        final result = await compressionRepo.compressPdf(
          filePath: _selectedFiles[i].path,
          quality: _getQualityValue(),
        );

        if (result.success) {
          successCount++;
        }

        if (mounted) {
          setState(() {
            _progress = (i + 1) / _selectedFiles.length;
          });
        }
      }

      if (mounted) {
        setState(() {
          _isCompressing = false;
        });

        if (successCount > 0) {
          final dialogResult = await ConversionSuccessDialog.show(
            context,
            title: 'Compression Complete!',
            message: '$successCount of ${_selectedFiles.length} PDFs compressed successfully.',
          );

          if (!mounted) return;
          
          await AdCounterService().incrementAndShowAd();

          switch (dialogResult) {
            case 'view_job':
            case 'history':
              context.go('/files');
              break;
            case 'stay':
              setState(() {
                _selectedFiles.clear();
              });
              break;
          }
        } else {
          _showSnackBar('Compression failed for all files', isSuccess: false);
        }
      }
    } on Exception catch (e) {
      _showSnackBar('Compression failed: ${_getErrorMessage(e)}',
          isSuccess: false);
      if (mounted) {
        setState(() {
          _isCompressing = false;
        });
      }
    }
  }

  int _getQualityValue() {
    switch (_compressionLevel) {
      case 'low':
        return 90;
      case 'high':
        return 50;
      case 'medium':
      default:
        return 75;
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

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  int _getTotalSize() {
    return _selectedFiles.fold(0, (sum, file) => sum + file.size);
  }

  int _getEstimatedSize() {
    final total = _getTotalSize();
    switch (_compressionLevel) {
      case 'low':
        return (total * 0.8).toInt();
      case 'medium':
        return (total * 0.5).toInt();
      case 'high':
        return (total * 0.2).toInt();
      default:
        return total;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: ref.tr('tool_compress'),
        actions: [
          if (_selectedFiles.isNotEmpty && !_isCompressing)
            GestureDetector(
              onTap: _clearAllFiles,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Tone.danger,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _isCompressing
          ? _buildCompressingView(theme, isDark)
          : _buildMainContent(theme, isDark),
      bottomNavigationBar:
          !_isCompressing ? _buildBottomBar(theme, isDark) : null,
    );
  }

  Widget _buildCompressingView(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Tone.signal.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.compress_rounded,
                size: 48,
                color: Tone.signal,
              ),
            ).animate(onPlay: (c) => c.repeat()).scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.08, 1.08),
                  duration: 600.ms,
                ),
            const SizedBox(height: 24),
            Text(
              'Compressing PDFs...',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(_progress * 100).toInt()}% complete',
              style: TextStyle(
                fontSize: 13,
                color: ink2Color,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: LinearProgressIndicator(
                value: _progress,
                backgroundColor: isDark ? Tone.darkLine : Tone.line,
                color: Tone.signal,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListGroup(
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
                            'PDF File Compressor',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Reduce PDF document file size for easy sharing.',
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
          ),
          const SizedBox(height: 16),

          _buildFileSelection(theme, isDark),
          const SizedBox(height: 16),

          if (_selectedFiles.isNotEmpty) ...[
            _buildCompressionOptions(theme, isDark),
            const SizedBox(height: 16),
            _buildCompressionPreview(theme, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildFileSelection(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PDF Files',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            if (_selectedFiles.isNotEmpty)
              Text(
                '${_selectedFiles.length} selected',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Tone.signal,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_selectedFiles.isEmpty)
          _buildDropZone(theme, isDark)
        else
          _buildFileList(theme, isDark),
      ],
    );
  }

  Widget _buildDropZone(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return GestureDetector(
      onTap: _pickFiles,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: lineStrong, width: 1.0),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Tone.signal.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.upload_file_rounded,
                size: 36,
                color: Tone.signal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Select PDF files',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to choose files to compress',
              style: TextStyle(
                fontSize: 12,
                color: ink2Color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileList(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Column(
      children: [
        ListGroup(
          children: _selectedFiles.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const TypeMark(extension: 'pdf', isDense: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: inkColor,
                          ),
                        ),
                        Text(
                          _formatFileSize(file.size),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ink2Color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _removeFile(index),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: ink2Color,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFiles,
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? Tone.darkSurface : Tone.surface,
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(
                color: isDark ? Tone.darkLineStrong : Tone.lineStrong,
              ),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 16, color: inkColor),
                const SizedBox(width: 6),
                Text(
                  'Add More PDFs',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: inkColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompressionOptions(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compression Preset',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InstrumentChip(
                label: 'Low (~20%)',
                isSelected: _compressionLevel == 'low',
                onTap: () => setState(() => _compressionLevel = 'low'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Medium (~50%)',
                isSelected: _compressionLevel == 'medium',
                onTap: () => setState(() => _compressionLevel = 'medium'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'High (~80%)',
                isSelected: _compressionLevel == 'high',
                onTap: () => setState(() => _compressionLevel = 'high'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompressionPreview(ThemeData theme, bool isDark) {
    final totalSize = _getTotalSize();
    final estimatedSize = _getEstimatedSize();
    final savings = totalSize - estimatedSize;
    final savingsPercent = totalSize > 0
        ? ((savings / totalSize) * 100).toStringAsFixed(0)
        : '0';

    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated Size Reduction',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Original: ${_formatFileSize(totalSize)}',
                    style: TextStyle(fontSize: 12.5, color: ink2Color),
                  ),
                  Text(
                    'Est: ${_formatFileSize(estimatedSize)} ($savingsPercent% saved)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Tone.signal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final dividerColor = isDark ? Tone.darkLine : Tone.line;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: dividerColor, width: 1.0)),
      ),
      child: SafeArea(
        child: PrimaryButton(
          text: 'Compress PDF',
          icon: Icons.compress_rounded,
          onPressed: _selectedFiles.isNotEmpty ? _startCompression : null,
        ),
      ),
    );
  }
}

class _PdfFile {
  final String path;
  final String name;
  final int size;

  _PdfFile({
    required this.path,
    required this.name,
    required this.size,
  });
}
