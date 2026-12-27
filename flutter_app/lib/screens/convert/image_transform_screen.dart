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
import '../../repositories/offline_conversion_repository.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/instrument_widgets.dart';

class ImageTransformScreen extends ConsumerStatefulWidget {
  const ImageTransformScreen({super.key});

  @override
  ConsumerState<ImageTransformScreen> createState() =>
      _ImageTransformScreenState();
}

class _ImageTransformScreenState extends ConsumerState<ImageTransformScreen> {
  String? _selectedFilePath;
  String? _selectedFileName;
  bool _isProcessing = false;

  // Transform options
  String _transformType = 'resize';
  int _resizeWidth = 800;
  int _resizeHeight = 600;
  bool _maintainAspectRatio = true;
  int _rotationAngle = 0;
  int _cropX = 0;
  int _cropY = 0;
  int _cropWidth = 100;
  int _cropHeight = 100;

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFilePath = result.files.first.path;
          _selectedFileName = result.files.first.name;
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick image: $e', isSuccess: false);
    }
  }

  Future<void> _processImage() async {
    if (_selectedFilePath == null) {
      _showSnackBar('Please select an image first', isSuccess: false);
      return;
    }

    final allowed = context.checkAndEnforceUsage(ref, 'transform', onSuccess: () {});
    if (!allowed) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final conversionRepo = ref.read(conversionRepositoryProvider);
      
      ConversionResult result;
      
      switch (_transformType) {
        case 'resize':
          result = await conversionRepo.resizeImage(
            filePath: _selectedFilePath!,
            width: _resizeWidth,
            height: _resizeHeight,
          );
          break;
        case 'rotate':
          result = await conversionRepo.transformImage(
            filePath: _selectedFilePath!,
            rotate: _rotationAngle,
          );
          break;
        case 'crop':
          result = await conversionRepo.cropImage(
            filePath: _selectedFilePath!,
            x: _cropX,
            y: _cropY,
            width: _cropWidth,
            height: _cropHeight,
          );
          break;
        default:
          throw Exception('Unknown transform type: $_transformType');
      }

      if (!result.success) {
        throw Exception(result.message);
      }

      _showSnackBar('Image transformed successfully!', isSuccess: true);
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      _showSnackBar('Failed to transform image: ${_getErrorMessage(e)}',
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
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return error.toString();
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

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: ref.tr('tool_transform'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File selection area
            _buildFileSelectionArea(theme, isDark),
            const SizedBox(height: 16),

            // Transform type selector
            _buildTransformTypeSelector(theme, isDark),
            const SizedBox(height: 16),

            // Options based on transform type
            _buildTransformOptions(theme, isDark),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(theme, isDark),
    );
  }

  Widget _buildFileSelectionArea(ThemeData theme, bool isDark) {
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: lineStrong, width: 1.0),
        ),
        child: Column(
          children: [
            if (_selectedFilePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  constraints: const BoxConstraints(
                    maxHeight: 180,
                    maxWidth: double.infinity,
                  ),
                  child: Image.file(
                    File(_selectedFilePath!),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 120,
                        color: isDark ? Tone.darkCanvas : Tone.canvas,
                        child: Icon(
                          Icons.broken_image_rounded,
                          size: 40,
                          color: Tone.danger,
                        ),
                      );
                    },
                  ),
                ),
              )
            else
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
              _selectedFileName ?? 'Select an Image',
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
                  ? 'Tap to change image'
                  : 'Tap to select an image file',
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

  Widget _buildTransformTypeSelector(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transform Type',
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
                label: 'Resize',
                isSelected: _transformType == 'resize',
                onTap: () => setState(() => _transformType = 'resize'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Rotate',
                isSelected: _transformType == 'rotate',
                onTap: () => setState(() => _transformType = 'rotate'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InstrumentChip(
                label: 'Crop',
                isSelected: _transformType == 'crop',
                onTap: () => setState(() => _transformType = 'crop'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTransformOptions(ThemeData theme, bool isDark) {
    switch (_transformType) {
      case 'resize':
        return _buildResizeOptions(theme, isDark);
      case 'rotate':
        return _buildRotateOptions(theme, isDark);
      case 'crop':
        return _buildCropOptions(theme, isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildResizeOptions(ThemeData theme, bool isDark) {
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
                'Resize Dimensions',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Width: $_resizeWidth px',
                style: TextStyle(fontSize: 13, color: inkColor, fontWeight: FontWeight.w500),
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
                  value: _resizeWidth.toDouble(),
                  min: 100,
                  max: 4000,
                  divisions: 39,
                  onChanged: (value) {
                    setState(() {
                      _resizeWidth = value.toInt();
                      if (_maintainAspectRatio) {
                        _resizeHeight = (_resizeWidth * 0.75).toInt();
                      }
                    });
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Height: $_resizeHeight px',
                style: TextStyle(fontSize: 13, color: inkColor, fontWeight: FontWeight.w500),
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
                  value: _resizeHeight.toDouble(),
                  min: 100,
                  max: 4000,
                  divisions: 39,
                  onChanged: _maintainAspectRatio
                      ? null
                      : (value) {
                          setState(() {
                            _resizeHeight = value.toInt();
                          });
                        },
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: Text(
                  'Maintain Aspect Ratio',
                  style: TextStyle(fontSize: 13.5, color: inkColor),
                ),
                value: _maintainAspectRatio,
                activeColor: Tone.signal,
                onChanged: (value) => setState(() => _maintainAspectRatio = value),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              Text(
                'Presets',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: inkColor),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _presetChip('640×480', 640, 480),
                  _presetChip('1280×720', 1280, 720),
                  _presetChip('1920×1080', 1920, 1080),
                  _presetChip('2560×1440', 2560, 1440),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _presetChip(String label, int w, int h) {
    final isSelected = _resizeWidth == w && _resizeHeight == h;
    return InstrumentChip(
      label: label,
      isSelected: isSelected,
      onTap: () => setState(() {
        _resizeWidth = w;
        _resizeHeight = h;
      }),
    );
  }

  Widget _buildRotateOptions(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rotation Settings',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Tone.signal.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Transform.rotate(
                    angle: _rotationAngle * 3.14159 / 180,
                    child: Icon(
                      Icons.image_rounded,
                      size: 48,
                      color: Tone.signal,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Angle: $_rotationAngle°',
                style: TextStyle(fontSize: 13, color: inkColor, fontWeight: FontWeight.w500),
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
                  value: _rotationAngle.toDouble(),
                  min: 0,
                  max: 360,
                  divisions: 72,
                  onChanged: (value) => setState(() => _rotationAngle = value.toInt()),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InstrumentChip(
                    label: '90° CW',
                    isSelected: _rotationAngle == 90,
                    onTap: () => setState(() => _rotationAngle = 90),
                  ),
                  InstrumentChip(
                    label: '180°',
                    isSelected: _rotationAngle == 180,
                    onTap: () => setState(() => _rotationAngle = 180),
                  ),
                  InstrumentChip(
                    label: '270° CCW',
                    isSelected: _rotationAngle == 270,
                    onTap: () => setState(() => _rotationAngle = 270),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCropOptions(ThemeData theme, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return ListGroup(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Crop Bounds',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 12),
              Text('Start X: $_cropX px', style: TextStyle(fontSize: 13, color: inkColor)),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: Tone.signal,
                  inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                  thumbColor: Tone.signal,
                ),
                child: Slider(
                  value: _cropX.toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 100,
                  onChanged: (value) => setState(() => _cropX = value.toInt()),
                ),
              ),
              Text('Start Y: $_cropY px', style: TextStyle(fontSize: 13, color: inkColor)),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: Tone.signal,
                  inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                  thumbColor: Tone.signal,
                ),
                child: Slider(
                  value: _cropY.toDouble(),
                  min: 0,
                  max: 1000,
                  divisions: 100,
                  onChanged: (value) => setState(() => _cropY = value.toInt()),
                ),
              ),
              Text('Width: $_cropWidth px', style: TextStyle(fontSize: 13, color: inkColor)),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: Tone.signal,
                  inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                  thumbColor: Tone.signal,
                ),
                child: Slider(
                  value: _cropWidth.toDouble(),
                  min: 50,
                  max: 2000,
                  divisions: 39,
                  onChanged: (value) => setState(() => _cropWidth = value.toInt()),
                ),
              ),
              Text('Height: $_cropHeight px', style: TextStyle(fontSize: 13, color: inkColor)),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: Tone.signal,
                  inactiveTrackColor: isDark ? Tone.darkLine : Tone.line,
                  thumbColor: Tone.signal,
                ),
                child: Slider(
                  value: _cropHeight.toDouble(),
                  min: 50,
                  max: 2000,
                  divisions: 39,
                  onChanged: (value) => setState(() => _cropHeight = value.toInt()),
                ),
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
          text: 'Transform Image',
          icon: Icons.transform_rounded,
          isLoading: _isProcessing,
          onPressed: _selectedFilePath != null ? _processImage : null,
        ),
      ),
    );
  }
}
