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

class ImageFormatScreen extends ConsumerStatefulWidget {
  const ImageFormatScreen({super.key});

  @override
  ConsumerState<ImageFormatScreen> createState() => _ImageFormatScreenState();
}

class _ImageFormatScreenState extends ConsumerState<ImageFormatScreen> {
  final List<String> _selectedFiles = [];
  String _targetFormat = 'png';
  int _quality = 85;
  bool _isConverting = false;
  double _progress = 0.0;

  final List<_FormatOption> _formatOptions = [
    const _FormatOption('png', 'PNG', 'Lossless, transparency', Icons.image_rounded, Colors.blue),
    const _FormatOption('jpg', 'JPG', 'Best for photos, smaller', Icons.photo_rounded, Colors.orange),
    const _FormatOption('webp', 'WebP', 'Modern, small size', Icons.web_rounded, Colors.green),
    const _FormatOption('gif', 'GIF', 'Supports animation', Icons.gif_rounded, Colors.purple),
    const _FormatOption('tiff', 'TIFF', 'High quality, uncompressed', Icons.high_quality_rounded, Colors.teal),
  ];

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFiles.addAll(
            result.files
                .where((f) => f.path != null)
                .map((f) => f.path!)
                .toList(),
          );
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick files: $e', isError: true);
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

  Future<void> _startConversion() async {
    if (_selectedFiles.isEmpty) {
      _showSnackBar('Please select at least one image', isError: true);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'format', onSuccess: () {});
    if (!allowed) return;

    setState(() {
      _isConverting = true;
      _progress = 0.0;
    });

    try {
      final conversionRepo = ref.read(conversionRepositoryProvider);
      int successCount = 0;
      int totalOriginalSize = 0;
      int totalResultSize = 0;

      for (int i = 0; i < _selectedFiles.length; i++) {
        final result = await conversionRepo.convertImageFormat(
          filePath: _selectedFiles[i],
          targetFormat: _targetFormat,
          quality: _quality,
        );

        if (result.success) {
          successCount++;
          if (result.originalSize != null) {
            totalOriginalSize += result.originalSize!;
          }
          if (result.compressedSize != null) {
            totalResultSize += result.compressedSize!;
          }
        }

        setState(() {
          _progress = (i + 1) / _selectedFiles.length;
        });
      }

      if (successCount > 0) {
        String message = '$successCount of ${_selectedFiles.length} images converted successfully!';
        if (totalResultSize > 0) {
          message += ' Result: ${_formatFileSize(totalResultSize)}';
          if (totalOriginalSize > 0) {
            message += ' (from ${_formatFileSize(totalOriginalSize)})';
          }
        }
        _showSnackBar(message, isError: false);
      } else {
        _showSnackBar('Conversion failed for all files', isError: true);
      }

      if (mounted) {
        context.go('/files');
      }
    } catch (e) {
      _showSnackBar('Conversion failed: ${_getErrorMessage(e)}', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isConverting = false;
        });
      }
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String _getErrorMessage(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return error.toString();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Tone.danger : AppTheme.successColor,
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

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: ref.tr('tool_format'),
      ),
      body: _isConverting
          ? _buildConvertingView(theme, isDark)
          : _buildMainContent(theme, isDark),
      bottomNavigationBar:
          _isConverting ? null : _buildBottomBar(theme, isDark),
    );
  }

  Widget _buildConvertingView(ThemeData theme, bool isDark) {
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
                color: Tone.signal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.swap_horiz_rounded,
                size: 48,
                color: Tone.signal,
              ),
            ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
            const SizedBox(height: 24),
            Text(
              'Converting...',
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
          // Info banner
          ListGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const TypeMark(extension: 'png', isDense: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Image Format Converter',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Convert images to PNG, JPG, WebP, GIF, or TIFF format.',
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

          // File selection area
          _buildFileSelectionArea(theme, isDark),
          const SizedBox(height: 16),

          // Target format selection
          _buildFormatSelection(theme, isDark),
          const SizedBox(height: 16),

          // Quality slider (for lossy formats)
          if (_targetFormat == 'jpg' || _targetFormat == 'webp')
            _buildQualitySlider(theme, isDark),
        ],
      ),
    );
  }

  Widget _buildFileSelectionArea(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Source Images',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            if (_selectedFiles.isNotEmpty)
              GestureDetector(
                onTap: _clearAllFiles,
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Tone.danger,
                  ),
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
                Icons.add_photo_alternate_rounded,
                size: 32,
                color: Tone.signal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap to select images',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Supports PNG, JPG, WebP, GIF, BMP, TIFF',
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
            final path = entry.value;
            final fileName = path.split('/').last;
            final ext = fileName.contains('.') ? fileName.split('.').last : 'img';
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  TypeMark(extension: ext, isDense: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: inkColor,
                      ),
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
                  'Add More Images',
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

  Widget _buildFormatSelection(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target Format',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 8),
        ListGroup(
          children: _formatOptions.map((option) {
            final isSelected = _targetFormat == option.format;
            return GestureDetector(
              onTap: () => setState(() => _targetFormat = option.format),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                color: isSelected
                    ? (isDark ? Tone.darkCanvas : Tone.canvas)
                    : Colors.transparent,
                child: Row(
                  children: [
                    TypeMark(extension: option.format, isDense: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            option.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: ink2Color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: Tone.signal,
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQualitySlider(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quality Setting',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 8),
        ListGroup(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Compression Quality',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: inkColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Tone.signal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          '$_quality%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Tone.signal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      activeTrackColor: Tone.signal,
                      inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                      thumbColor: Tone.signal,
                    ),
                    child: Slider(
                      value: _quality.toDouble(),
                      min: 10,
                      max: 100,
                      divisions: 18,
                      onChanged: (value) => setState(() => _quality = value.toInt()),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Smaller Size', style: TextStyle(fontSize: 11, color: ink2Color)),
                      Text('Best Quality', style: TextStyle(fontSize: 11, color: ink2Color)),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
          text: 'Convert Images',
          icon: Icons.swap_horiz_rounded,
          onPressed: _selectedFiles.isNotEmpty ? _startConversion : null,
        ),
      ),
    );
  }
}

class _FormatOption {
  final String format;
  final String label;
  final String description;
  final IconData icon;
  final Color color;

  const _FormatOption(
    this.format,
    this.label,
    this.description,
    this.icon,
    this.color,
  );
}
