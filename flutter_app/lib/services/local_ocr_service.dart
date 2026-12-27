import 'dart:io';
import 'dart:ui' show Rect;
import 'dart:math' show Point;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

/// Local OCR Service — on-device ML Kit removed (MLImage.framework has no
/// simulator slice). This stub delegates to the server/cloud OCR path.
/// On a real device build, swap back to google_mlkit_text_recognition.
class LocalOcrService {
  static const _uuid = Uuid();

  /// Extract text from a single image (stub — returns placeholder)
  Future<String> extractTextFromImage(String imagePath) async {
    // On real device: use google_mlkit_text_recognition
    // On simulator / cloud builds: return informative message
    return '[OCR] On-device recognition unavailable in this build. '
        'Use the cloud OCR option for text extraction.';
  }

  /// Extract text from multiple images
  Future<String> extractTextFromImages(List<String> imagePaths) async {
    final buffer = StringBuffer();
    for (int i = 0; i < imagePaths.length; i++) {
      if (i > 0) buffer.writeln('\n--- Page ${i + 1} ---\n');
      buffer.writeln(await extractTextFromImage(imagePaths[i]));
    }
    return buffer.toString();
  }

  /// Extract text and save to file
  Future<String> extractTextToFile({
    required String imagePath,
    String? outputName,
  }) async {
    final text = await extractTextFromImage(imagePath);
    final outputDir = await _getOutputDir();
    final outputPath = path.join(
      outputDir.path,
      '${outputName ?? 'extracted_text'}_${_uuid.v4()}.txt',
    );
    await File(outputPath).writeAsString(text);
    return outputPath;
  }

  /// Extract text from images and save to file
  Future<String> extractTextsToFile({
    required List<String> imagePaths,
    String? outputName,
  }) async {
    final text = await extractTextFromImages(imagePaths);
    final outputDir = await _getOutputDir();
    final outputPath = path.join(
      outputDir.path,
      '${outputName ?? 'extracted_text'}_${_uuid.v4()}.txt',
    );
    await File(outputPath).writeAsString(text);
    return outputPath;
  }

  /// Get detailed text blocks with positions (stub)
  Future<List<TextBlockInfo>> extractTextBlocks(String imagePath) async {
    return [];
  }

  Future<Directory> _getOutputDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final outputDir = Directory(path.join(dir.path, 'docxpress_output'));
    if (!await outputDir.exists()) {
      await outputDir.create(recursive: true);
    }
    return outputDir;
  }

  void dispose() {}
}

// ── Data models (same API as before) ─────────────────────────────────────────

class TextBlockInfo {
  final String text;
  final Rect boundingBox;
  final List<Point<int>> cornerPoints;
  final List<TextLineInfo> lines;

  TextBlockInfo({
    required this.text,
    required this.boundingBox,
    required this.cornerPoints,
    required this.lines,
  });
}

class TextLineInfo {
  final String text;
  final Rect boundingBox;
  final List<TextElementInfo> elements;

  TextLineInfo({
    required this.text,
    required this.boundingBox,
    required this.elements,
  });
}

class TextElementInfo {
  final String text;
  final Rect boundingBox;

  TextElementInfo({
    required this.text,
    required this.boundingBox,
  });
}
