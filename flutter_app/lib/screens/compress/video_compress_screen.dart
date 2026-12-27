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

class VideoCompressScreen extends ConsumerStatefulWidget {
  const VideoCompressScreen({super.key});

  @override
  ConsumerState<VideoCompressScreen> createState() =>
      _VideoCompressScreenState();
}

class _VideoCompressScreenState extends ConsumerState<VideoCompressScreen> {
  String? _selectedFilePath;
  String? _selectedFileName;
  int _selectedFileSize = 0;
  bool _isProcessing = false;
  double _progress = 0.0;

  // Compression settings
  String _quality = 'medium';
  String _resolution = 'original';
  int _bitrate = 2000;
  bool _removeAudio = false;

  final List<String> _resolutionOptions = [
    'original',
    '1080p',
    '720p',
    '480p',
    '360p',
  ];

  Future<void> _pickVideo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFilePath = result.files.first.path;
          _selectedFileName = result.files.first.name;
          _selectedFileSize = result.files.first.size;
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick video: $e', isSuccess: false);
    }
  }

  Future<void> _compressVideo() async {
    if (_selectedFilePath == null) {
      _showSnackBar('Please select a video first', isSuccess: false);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'compress_video', onSuccess: () {});
    if (!allowed) return;

    final compressionRepo = ref.read(compressionRepositoryProvider);
    
    if (!compressionRepo.isVideoCompressionAvailable) {
      _showVideoCompressionUnavailableDialog();
      return;
    }

    setState(() {
      _isProcessing = true;
      _progress = 0.0;
    });

    try {
      final result = await compressionRepo.compressVideo(
        filePath: _selectedFilePath!,
        preset: _quality,
        resolution: _resolution == 'original' ? null : _resolution,
        bitrate: _bitrate,
      );

      if (mounted) {
        setState(() {
          _progress = 1.0;
          _isProcessing = false;
        });

        if (result.success) {
          _showSnackBar('Video compressed successfully!', isSuccess: true);
          context.go('/files');
        } else {
          _showSnackBar(result.message, isSuccess: false);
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

  void _showVideoCompressionUnavailableDialog() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Tone.darkSurface : Tone.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(kRadius))),
        title: Row(
          children: [
            Icon(Icons.info_outline_rounded, color: Tone.signal),
            const SizedBox(width: 12),
            const Text('Video Compression'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Video compression is not available in offline mode.',
              style: TextStyle(fontSize: 14, color: isDark ? Tone.darkInk : Tone.ink),
            ),
            const SizedBox(height: 8),
            Text(
              'For now, you can compress images and PDFs offline.',
              style: TextStyle(fontSize: 12.5, color: isDark ? Tone.darkInk2 : Tone.ink2),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: Tone.signal, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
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

  int _estimateCompressedSize() {
    if (_selectedFileSize == 0) return 0;
    double ratio = 0.5;
    if (_quality == 'high') ratio = 0.8;
    if (_quality == 'low') ratio = 0.3;
    return (_selectedFileSize * ratio).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: ref.tr('tool_compress_video'),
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
                Icons.video_settings_rounded,
                size: 48,
                color: Tone.signal,
              ),
            ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
            const SizedBox(height: 24),
            Text(
              'Compressing Video...',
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
                    const TypeMark(extension: 'mp4', isDense: false, icon: Icons.videocam_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Video Compressor',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: inkColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Reduce video size for fast upload & streaming.',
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

          if (_selectedFilePath != null) ...[
            _buildQualityPresets(theme, isDark),
            const SizedBox(height: 16),
            _buildAdvancedSettings(theme, isDark),
            const SizedBox(height: 16),
            _buildEstimatedResult(theme, isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildFileSelection(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return GestureDetector(
      onTap: _pickVideo,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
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
                _selectedFilePath != null
                    ? Icons.videocam_rounded
                    : Icons.video_call_rounded,
                size: 36,
                color: Tone.signal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _selectedFileName ?? 'Select a Video File',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: inkColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _selectedFilePath != null
                  ? '${_formatFileSize(_selectedFileSize)} • Tap to change'
                  : 'Tap to select MP4, MOV, or AVI video',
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

  Widget _buildQualityPresets(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quality Preset',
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
                label: 'High (80%)',
                isSelected: _quality == 'high',
                onTap: () => setState(() => _quality = 'high'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Medium (50%)',
                isSelected: _quality == 'medium',
                onTap: () => setState(() => _quality = 'medium'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Low (30%)',
                isSelected: _quality == 'low',
                onTap: () => setState(() => _quality = 'low'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdvancedSettings(ThemeData theme, bool isDark) {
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
                'Resolution & Bitrate',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _resolutionOptions.map((res) {
                  final isSelected = _resolution == res;
                  return InstrumentChip(
                    label: res == 'original' ? 'Original' : res,
                    isSelected: isSelected,
                    onTap: () => setState(() => _resolution = res),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Bitrate', style: TextStyle(fontSize: 13, color: inkColor)),
                  Text('$_bitrate kbps', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Tone.signal)),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: Tone.signal,
                  inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                  thumbColor: Tone.signal,
                ),
                child: Slider(
                  value: _bitrate.toDouble(),
                  min: 500,
                  max: 8000,
                  divisions: 15,
                  onChanged: (v) => setState(() => _bitrate = v.toInt()),
                ),
              ),
              SwitchListTile(
                title: Text(
                  'Remove Audio Track',
                  style: TextStyle(fontSize: 13.5, color: inkColor, fontWeight: FontWeight.w500),
                ),
                value: _removeAudio,
                activeColor: Tone.signal,
                onChanged: (v) => setState(() => _removeAudio = v),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEstimatedResult(ThemeData theme, bool isDark) {
    final estimatedSize = _estimateCompressedSize();
    final savings = _selectedFileSize - estimatedSize;
    final savingsPercent = _selectedFileSize > 0
        ? ((savings / _selectedFileSize) * 100).toStringAsFixed(0)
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
                'Estimated Result',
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
                    'Original: ${_formatFileSize(_selectedFileSize)}',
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
          text: 'Compress Video',
          icon: Icons.compress_rounded,
          onPressed: _selectedFilePath != null ? _compressVideo : null,
        ),
      ),
    );
  }
}
