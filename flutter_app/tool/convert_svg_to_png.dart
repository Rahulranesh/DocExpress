import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Convert Thunder DX SVG to PNG
/// Run: flutter run -t tool/convert_svg_to_png.dart

void main() {
  runApp(const SVGConverterApp());
}

class SVGConverterApp extends StatelessWidget {
  const SVGConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SVG to PNG Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ConverterScreen(),
    );
  }
}

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final GlobalKey _iconKey = GlobalKey();
  bool _isConverting = false;
  String _status = 'Ready to convert Thunder DX icon';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thunder DX Icon Converter'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Thunder DX Icon',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              
              // Preview
              RepaintBoundary(
                key: _iconKey,
                child: SizedBox(
                  width: 512,
                  height: 512,
                  child: _buildThunderDXIcon(),
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                _status,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              if (_isConverting)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  onPressed: _convertToPNG,
                  icon: const Icon(Icons.download),
                  label: const Text('Convert to PNG (512x512)'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThunderDXIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0EA5E9), // Sky Blue
            Color(0xFF0284C7), // Deep Blue
            Color(0xFF0369A1), // Darker Blue
          ],
        ),
        borderRadius: BorderRadius.circular(128),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            left: 20,
            top: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF2DD4BF).withValues(alpha: 0.3),
                    const Color(0xFF06B6D4).withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF2DD4BF).withValues(alpha: 0.3),
                    const Color(0xFF06B6D4).withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Grid pattern
          CustomPaint(
            size: const Size(512, 512),
            painter: GridPainter(),
          ),
          
          // Thunder glow
          Center(
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFEB3B).withValues(alpha: 0.2),
                    const Color(0xFF2DD4BF).withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // D letter - LEFT
          Positioned(
            left: 60,
            top: 180,
            child: Text(
              'D',
              style: TextStyle(
                fontSize: 200,
                fontWeight: FontWeight.w900,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [
                      Colors.white,
                      Color(0xFFE0F2FE),
                      Color(0xFFBAE6FD),
                    ],
                  ).createShader(const Rect.fromLTWH(0, 0, 200, 200)),
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          
          // Thunder bolt - CENTER
          Center(
            child: CustomPaint(
              size: const Size(120, 280),
              painter: ThunderBoltPainter(),
            ),
          ),
          
          // X letter - RIGHT
          Positioned(
            right: 60,
            top: 180,
            child: Text(
              'X',
              style: TextStyle(
                fontSize: 200,
                fontWeight: FontWeight.w900,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [
                      Colors.white,
                      Color(0xFFE0F2FE),
                      Color(0xFFBAE6FD),
                    ],
                  ).createShader(const Rect.fromLTWH(0, 0, 200, 200)),
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          
          // Energy particles
          ...List.generate(6, (index) {
            final positions = [
              const Offset(120, 180),
              const Offset(392, 180),
              const Offset(120, 340),
              const Offset(392, 340),
              const Offset(256, 100),
              const Offset(256, 420),
            ];
            return Positioned(
              left: positions[index].dx - 5,
              top: positions[index].dy - 5,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFF2DD4BF),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
          
          // Sparkles
          ...List.generate(4, (index) {
            final positions = [
              const Offset(275, 135),
              const Offset(235, 250),
              const Offset(315, 245),
              const Offset(240, 380),
            ];
            return Positioned(
              left: positions[index].dx - 4,
              top: positions[index].dy - 4,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _convertToPNG() async {
    setState(() {
      _isConverting = true;
      _status = 'Converting...';
    });

    try {
      await Future.delayed(const Duration(milliseconds: 100));

      final RenderRepaintBoundary boundary =
          _iconKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Save main icon
      final file = File('assets/icons/app_icon.png');
      await file.writeAsBytes(pngBytes);

      // Save foreground
      final fileForeground = File('assets/icons/app_icon_foreground.png');
      await fileForeground.writeAsBytes(pngBytes);

      setState(() {
        _status = '✅ Success! Saved to:\n'
            '• assets/icons/app_icon.png\n'
            '• assets/icons/app_icon_foreground.png\n\n'
            'Now run: flutter pub run flutter_launcher_icons';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thunder DX icon converted successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
      });
    } finally {
      setState(() {
        _isConverting = false;
      });
    }
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    // Horizontal lines
    for (var i = 128.0; i < size.height; i += 128) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    // Vertical lines
    for (var i = 128.0; i < size.width; i += 128) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ThunderBoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.67, 0) // Top
      ..lineTo(size.width * 0.17, size.height * 0.49) // Middle left
      ..lineTo(size.width * 0.54, size.height * 0.49) // Middle center
      ..lineTo(size.width * 0.27, size.height) // Bottom
      ..lineTo(size.width * 0.87, size.height * 0.43) // Middle right
      ..lineTo(size.width * 0.50, size.height * 0.43) // Middle center
      ..close();

    // Glow effect
    final glowPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFEB3B),
          Color(0xFFFDD835),
          Color(0xFF2DD4BF),
          Color(0xFF06B6D4),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawPath(path, glowPaint);

    // Main thunder
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFEB3B),
          Color(0xFFFDD835),
          Color(0xFF2DD4BF),
          Color(0xFF06B6D4),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);

    // Outline
    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
