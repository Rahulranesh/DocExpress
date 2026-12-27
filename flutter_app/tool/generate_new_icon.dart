import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Generate modern app icons for DocXpress
/// Run: flutter run -t tool/generate_new_icon.dart

void main() {
  runApp(const IconGeneratorApp());
}

class IconGeneratorApp extends StatelessWidget {
  const IconGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocXpress Icon Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const IconGeneratorScreen(),
    );
  }
}

class IconGeneratorScreen extends StatefulWidget {
  const IconGeneratorScreen({super.key});

  @override
  State<IconGeneratorScreen> createState() => _IconGeneratorScreenState();
}

class _IconGeneratorScreenState extends State<IconGeneratorScreen> {
  final GlobalKey _iconKey1 = GlobalKey();
  final GlobalKey _iconKey2 = GlobalKey();
  final GlobalKey _iconKey3 = GlobalKey();
  final GlobalKey _iconKey4 = GlobalKey();
  final GlobalKey _iconKey5 = GlobalKey();

  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DocXpress Icon Generator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Your Icon Design',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Click on any icon to generate it as app_icon.png',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 32),

            // Icon Option 1: Modern Gradient Document
            _buildIconOption(
              'Option 1: Modern Gradient Document',
              'Clean gradient with document icon',
              _iconKey1,
              _buildModernGradientIcon(),
            ),

            const SizedBox(height: 32),

            // Icon Option 2: Minimalist Blue
            _buildIconOption(
              'Option 2: Minimalist Blue',
              'Simple and professional',
              _iconKey2,
              _buildMinimalistIcon(),
            ),

            const SizedBox(height: 32),

            // Icon Option 3: Bold Orange
            _buildIconOption(
              'Option 3: Bold Orange',
              'Vibrant and eye-catching',
              _iconKey3,
              _buildBoldOrangeIcon(),
            ),

            const SizedBox(height: 32),

            // Icon Option 4: Purple Gradient
            _buildIconOption(
              'Option 4: Purple Gradient',
              'Modern and elegant',
              _iconKey4,
              _buildPurpleGradientIcon(),
            ),

            const SizedBox(height: 32),

            // Icon Option 5: Teal Professional
            _buildIconOption(
              'Option 5: Teal Professional',
              'Professional and trustworthy',
              _iconKey5,
              _buildTealIcon(),
            ),

            const SizedBox(height: 32),

            if (_isGenerating)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating icon...'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconOption(
    String title,
    String description,
    GlobalKey key,
    Widget icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Preview at 512x512
            RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 512,
                height: 512,
                child: icon,
              ),
            ),
            const SizedBox(width: 24),
            // Smaller preview
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Transform.scale(
                  scale: 0.25,
                  child: icon,
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () => _generateIcon(key, title),
              icon: const Icon(Icons.download),
              label: const Text('Generate'),
            ),
          ],
        ),
      ],
    );
  }

  // Option 1: Modern Gradient Document
  Widget _buildModernGradientIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2196F3), // Blue
            Color(0xFF1976D2), // Darker Blue
          ],
        ),
        borderRadius: BorderRadius.circular(128),
      ),
      child: Center(
        child: Container(
          width: 300,
          height: 360,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              // Document lines
              Positioned(
                left: 40,
                top: 80,
                child: Container(
                  width: 220,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              Positioned(
                left: 40,
                top: 120,
                child: Container(
                  width: 180,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              Positioned(
                left: 40,
                top: 160,
                child: Container(
                  width: 220,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              // Arrow/Transform icon
              Positioned(
                right: 30,
                bottom: 30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2196F3),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Option 2: Minimalist Blue
  Widget _buildMinimalistIcon() {
    return Container(
      color: const Color(0xFF1976D2),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'DX',
              style: TextStyle(
                fontSize: 200,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: -8,
              ),
            ),
            Container(
              width: 280,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Option 3: Bold Orange
  Widget _buildBoldOrangeIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF6B35), // Orange
            Color(0xFFFF8C42), // Light Orange
          ],
        ),
        borderRadius: BorderRadius.circular(128),
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Document shape
            Container(
              width: 280,
              height: 340,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            // Lightning bolt for speed
            const Icon(
              Icons.bolt_rounded,
              size: 180,
              color: Color(0xFFFF6B35),
            ),
          ],
        ),
      ),
    );
  }

  // Option 4: Purple Gradient
  Widget _buildPurpleGradientIcon() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6A1B9A), // Purple
            Color(0xFF9C27B0), // Light Purple
          ],
        ),
        borderRadius: BorderRadius.circular(128),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Document icon
            Container(
              width: 240,
              height: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_rounded,
                    size: 120,
                    color: Color(0xFF6A1B9A),
                  ),
                  SizedBox(height: 16),
                  Icon(
                    Icons.arrow_downward_rounded,
                    size: 40,
                    color: Color(0xFF9C27B0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Option 5: Teal Professional
  Widget _buildTealIcon() {
    return Container(
      color: const Color(0xFF00897B),
      child: Center(
        child: Container(
          width: 320,
          height: 380,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              // Top bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 60,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00897B),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                ),
              ),
              // Document content
              Positioned(
                left: 40,
                top: 100,
                right: 40,
                child: Column(
                  children: [
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00897B).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00897B).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 16,
                      width: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00897B).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
              // Check mark
              const Positioned(
                right: 30,
                bottom: 30,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 80,
                  color: Color(0xFF00897B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateIcon(GlobalKey key, String title) async {
    setState(() => _isGenerating = true);

    try {
      // Wait for next frame
      await Future.delayed(const Duration(milliseconds: 100));

      // Get the render object
      final RenderRepaintBoundary boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;

      // Convert to image
      final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Save to file
      final file = File('assets/icons/app_icon.png');
      await file.writeAsBytes(pngBytes);

      // Also save foreground
      final fileForeground = File('assets/icons/app_icon_foreground.png');
      await fileForeground.writeAsBytes(pngBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title generated successfully!'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Open Folder',
              textColor: Colors.white,
              onPressed: () {
                // Open assets/icons folder
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }
}
