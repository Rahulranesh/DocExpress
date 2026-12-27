import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../providers/premium_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/instrument_widgets.dart';
import '../../services/ad_counter_service.dart';

class ImageCompressScreen extends ConsumerStatefulWidget {
  const ImageCompressScreen({super.key});

  @override
  ConsumerState<ImageCompressScreen> createState() =>
      _ImageCompressScreenState();
}

class _ImageCompressScreenState extends ConsumerState<ImageCompressScreen> {
  final List<_ImageFile> _selectedImages = [];
  bool _isProcessing = false;
  double _progress = 0.0;

  // Compression options
  int _quality = 70;
  String _compressionLevel = 'medium'; // 'low', 'medium', 'high'
  bool _preserveMetadata = false;
  bool _resizeIfLarger = true;
  int _maxWidth = 1920;
  int _maxHeight = 1080;

  Future<void> _pickImages() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          for (final file in result.files) {
            if (file.path != null) {
              _selectedImages.add(_ImageFile(
                path: file.path!,
                name: file.name,
                size: file.size,
              ));
            }
          }
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick images: $e', isSuccess: false);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _clearAllImages() {
    setState(() {
      _selectedImages.clear();
    });
  }

  Future<void> _compressImages() async {
    if (_selectedImages.isEmpty) {
      _showSnackBar('Please select at least one image', isSuccess: false);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'compress_img', onSuccess: () {});
    if (!allowed) return;

    setState(() {
      _isProcessing = true;
      _progress = 0.0;
    });

    try {
      final compressionRepo = ref.read(compressionRepositoryProvider);
      final totalSteps = _selectedImages.length * 2;
      int currentStep = 0;
      String? lastJobId;
      int totalOriginalSize = 0;
      int totalCompressedSize = 0;
      int successCount = 0;

      for (final image in _selectedImages) {
        final result = await compressionRepo.compressImage(
          filePath: image.path,
          quality: _quality,
          maxWidth: _resizeIfLarger ? _maxWidth : null,
          maxHeight: _resizeIfLarger ? _maxHeight : null,
        );
        currentStep += 2;
        lastJobId = result.outputPath;

        if (result.success) {
          successCount++;
          totalOriginalSize += result.originalSize ?? image.size;
          totalCompressedSize += result.compressedSize ?? 0;
        }

        if (mounted) {
          setState(() {
            _progress = currentStep / totalSteps;
          });
        }
      }

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        final savings = totalOriginalSize - totalCompressedSize;
        final savingsPercent =
            totalOriginalSize > 0 ? (savings / totalOriginalSize * 100) : 0.0;
        final result = await ConversionSuccessDialog.show(
          context,
          title: 'Compression Complete!',
          message: successCount > 0
              ? '$successCount of ${_selectedImages.length} images compressed. '
                  'Actual: ${_formatFileSize(totalOriginalSize)} → ${_formatFileSize(totalCompressedSize)} '
                  '(${savingsPercent.toStringAsFixed(0)}% saved).'
              : 'No images were compressed successfully.',
          jobId: lastJobId,
        );

        if (!mounted) return;
        
        await AdCounterService().incrementAndShowAd();

        switch (result) {
          case 'view_job':
          case 'history':
            context.go(AppRoutes.files);
            break;
          case 'stay':
            setState(() {
              _selectedImages.clear();
            });
            break;
        }
      }
    } on Exception catch (e) {
      _showSnackBar('Compression failed: ${_getErrorMessage(e)}',
          isSuccess: false);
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

  void _setCompressionLevel(String level) {
    setState(() {
      _compressionLevel = level;
      switch (level) {
        case 'low':
          _quality = 85;
          break;
        case 'medium':
          _quality = 70;
          break;
        case 'high':
          _quality = 50;
          break;
      }
    });
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  int _estimateCompressedSize() {
    final totalSize = _selectedImages.fold<int>(0, (sum, f) => sum + f.size);
    final ratio = _quality / 100;
    return (totalSize * ratio * 0.8).toInt();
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
        title: ref.tr('tool_compress_img'),
        actions: [
          if (_selectedImages.isNotEmpty && !_isProcessing)
            GestureDetector(
              onTap: _clearAllImages,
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
      body: _isProcessing
          ? _buildProcessingView(theme, isDark)
          : _buildMainContent(theme, isDark),
      bottomNavigationBar:
          !_isProcessing ? _buildBottomBar(theme, isDark) : null,
    );
  }

  Widget _buildProcessingView(ThemeData theme, bool isDark) {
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
                  end: const Offset(0.92, 0.92),
                  duration: 800.ms,
                ),
            const SizedBox(height: 24),
            Text(
              'Compressing...',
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
                            'Image Compressor',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Reduce file size while preserving high visual quality.',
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

          // Compression options
          if (_selectedImages.isNotEmpty) ...[
            _buildCompressionLevelSelector(theme, isDark),
            const SizedBox(height: 16),
            _buildQualitySlider(theme, isDark),
            const SizedBox(height: 16),
            _buildAdvancedOptions(theme, isDark),
            const SizedBox(height: 16),
            _buildEstimation(theme, isDark),
          ],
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
              'Select Images',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
            ),
            if (_selectedImages.isNotEmpty)
              Text(
                '${_selectedImages.length} selected',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Tone.signal,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_selectedImages.isEmpty)
          _buildDropZone(theme, isDark)
        else
          _buildImageList(theme, isDark),
      ],
    );
  }

  Widget _buildDropZone(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return GestureDetector(
      onTap: _pickImages,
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
                size: 36,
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
              'Supports JPG, PNG, WebP, GIF',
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

  Widget _buildImageList(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Column(
      children: [
        ListGroup(
          children: _selectedImages.asMap().entries.map((entry) {
            final index = entry.key;
            final image = entry.value;
            final ext = image.name.contains('.') ? image.name.split('.').last : 'img';
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  TypeMark(extension: ext, isDense: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          image.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: inkColor,
                          ),
                        ),
                        Text(
                          _formatFileSize(image.size),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ink2Color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _removeImage(index),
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
          onTap: _pickImages,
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

  Widget _buildCompressionLevelSelector(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compression Level',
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
                label: 'Low',
                isSelected: _compressionLevel == 'low',
                onTap: () => _setCompressionLevel('low'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Medium',
                isSelected: _compressionLevel == 'medium',
                onTap: () => _setCompressionLevel('medium'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'High',
                isSelected: _compressionLevel == 'high',
                onTap: () => _setCompressionLevel('high'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQualitySlider(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return ListGroup(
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
                    'Target Quality',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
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
                  onChanged: (value) {
                    setState(() {
                      _quality = value.toInt();
                      if (_quality >= 80) _compressionLevel = 'low';
                      else if (_quality >= 60) _compressionLevel = 'medium';
                      else _compressionLevel = 'high';
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Smaller file', style: TextStyle(fontSize: 11, color: ink2Color)),
                  Text('Better quality', style: TextStyle(fontSize: 11, color: ink2Color)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdvancedOptions(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                title: Text(
                  'Preserve Metadata',
                  style: TextStyle(fontSize: 13.5, color: inkColor, fontWeight: FontWeight.w500),
                ),
                subtitle: const Text('Keep EXIF & location data', style: TextStyle(fontSize: 11.5)),
                value: _preserveMetadata,
                activeColor: Tone.signal,
                onChanged: (v) => setState(() => _preserveMetadata = v),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                title: Text(
                  'Resize if Larger',
                  style: TextStyle(fontSize: 13.5, color: inkColor, fontWeight: FontWeight.w500),
                ),
                subtitle: Text('Max: ${_maxWidth}×$_maxHeight px', style: const TextStyle(fontSize: 11.5)),
                value: _resizeIfLarger,
                activeColor: Tone.signal,
                onChanged: (v) => setState(() => _resizeIfLarger = v),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEstimation(ThemeData theme, bool isDark) {
    final estimatedSize = _estimateCompressedSize();
    final totalSize = _selectedImages.fold<int>(0, (sum, f) => sum + f.size);
    final savings = totalSize - estimatedSize;
    final savingsPercent = totalSize > 0
        ? ((savings / totalSize) * 100).toStringAsFixed(0)
        : '0';

    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated Savings',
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
                    style: TextStyle(fontSize: 12.5, color: isDark ? Tone.darkInk2 : Tone.ink2),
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
          text: 'Compress Images',
          icon: Icons.compress_rounded,
          onPressed: _selectedImages.isNotEmpty ? _compressImages : null,
        ),
      ),
    );
  }
}

class _ImageFile {
  final String path;
  final String name;
  final int size;

  _ImageFile({
    required this.path,
    required this.name,
    required this.size,
  });
}
