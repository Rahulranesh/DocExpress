import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

class CameraViewfinder extends ConsumerStatefulWidget {
  final Function(String imagePath) onImageCaptured;
  final VoidCallback onPickFromGallery;

  const CameraViewfinder({
    super.key,
    required this.onImageCaptured,
    required this.onPickFromGallery,
  });

  @override
  ConsumerState<CameraViewfinder> createState() => _CameraViewfinderState();
}

class _CameraViewfinderState extends ConsumerState<CameraViewfinder>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _flashOn = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _errorMessage = 'No cameras found on this device');
        return;
      }
      final rearCamera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      _controller = CameraController(
        rearCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _controller!.initialize();
      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'Camera error: $e');
    }
  }

  Future<void> _capture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final file = await _controller!.takePicture();
      widget.onImageCaptured(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    final newMode = _flashOn ? FlashMode.off : FlashMode.torch;
    await _controller!.setFlashMode(newMode);
    if (mounted) setState(() => _flashOn = !_flashOn);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(colorPaletteProvider);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          if (_isInitialized && _controller != null)
            CameraPreview(_controller!)
          else if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(kGutter),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 64),
                    const SizedBox(height: 16),
                    Text(_errorMessage!, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Document guide overlay
          if (_isInitialized) _DocumentGuideOverlay(accentColor: primaryColor),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: kGutter, vertical: 12),
              child: Row(
                children: [
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  const Spacer(),
                  // Title
                  const Text(
                    'Scan Document',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  // Flash toggle
                  GestureDetector(
                    onTap: _toggleFlash,
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: _flashOn ? Colors.amber.withOpacity(0.8) : Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom bar — gallery + capture FAB
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: kGutter, vertical: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Gallery button
                    GestureDetector(
                      onTap: widget.onPickFromGallery,
                      child: Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        child: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 24),
                      ),
                    ),

                    // Capture FAB
                    GestureDetector(
                      onTap: _capture,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: _isCapturing ? 60 : 68,
                        height: _isCapturing ? 60 : 68,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.4),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: _isCapturing
                            ? const Padding(
                                padding: EdgeInsets.all(18),
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 30),
                      ),
                    ),

                    // Placeholder for symmetry
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Document guide overlay — corner brackets + animated scan line
class _DocumentGuideOverlay extends StatefulWidget {
  final Color accentColor;
  const _DocumentGuideOverlay({required this.accentColor});

  @override
  State<_DocumentGuideOverlay> createState() => _DocumentGuideOverlayState();
}

class _DocumentGuideOverlayState extends State<_DocumentGuideOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final guideW = w * 0.78;
        final guideH = guideW * 1.35; // A4 ratio
        final left = (w - guideW) / 2;
        final top = (h - guideH) / 2;

        return AnimatedBuilder(
          animation: _scanAnimation,
          builder: (context, _) {
            return CustomPaint(
              painter: _OverlayPainter(
                guideRect: Rect.fromLTWH(left, top, guideW, guideH),
                accentColor: widget.accentColor,
                scanProgress: _scanAnimation.value,
              ),
            );
          },
        );
      },
    );
  }
}

class _OverlayPainter extends CustomPainter {
  final Rect guideRect;
  final Color accentColor;
  final double scanProgress;

  _OverlayPainter({
    required this.guideRect,
    required this.accentColor,
    required this.scanProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Darken everything outside the guide
    final outerPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final innerPath = Path()
      ..addRRect(RRect.fromRectAndRadius(guideRect, const Radius.circular(4)));
    final combined = Path.combine(PathOperation.difference, outerPath, innerPath);
    canvas.drawPath(combined, Paint()..color = Colors.black.withOpacity(0.55));

    // Corner brackets
    final bracketPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const bLen = 22.0;
    final l = guideRect.left;
    final t = guideRect.top;
    final r = guideRect.right;
    final b = guideRect.bottom;
    // TL
    canvas.drawLine(Offset(l, t + bLen), Offset(l, t), bracketPaint);
    canvas.drawLine(Offset(l, t), Offset(l + bLen, t), bracketPaint);
    // TR
    canvas.drawLine(Offset(r - bLen, t), Offset(r, t), bracketPaint);
    canvas.drawLine(Offset(r, t), Offset(r, t + bLen), bracketPaint);
    // BL
    canvas.drawLine(Offset(l, b - bLen), Offset(l, b), bracketPaint);
    canvas.drawLine(Offset(l, b), Offset(l + bLen, b), bracketPaint);
    // BR
    canvas.drawLine(Offset(r - bLen, b), Offset(r, b), bracketPaint);
    canvas.drawLine(Offset(r, b), Offset(r, b - bLen), bracketPaint);

    // Scan line
    final scanY = guideRect.top + guideRect.height * scanProgress;
    final scanPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, accentColor.withOpacity(0.8), Colors.transparent],
      ).createShader(Rect.fromLTWH(guideRect.left, scanY, guideRect.width, 2))
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(guideRect.left + 4, scanY),
      Offset(guideRect.right - 4, scanY),
      scanPaint,
    );
  }

  @override
  bool shouldRepaint(_OverlayPainter oldDelegate) =>
      oldDelegate.scanProgress != scanProgress;
}
