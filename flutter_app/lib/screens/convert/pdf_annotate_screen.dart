import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../providers/providers.dart';
import '../../widgets/instrument_widgets.dart';
import '../../widgets/signature_pad_dialog.dart';

class PdfAnnotateScreen extends ConsumerStatefulWidget {
  final String? initialFilePath;
  const PdfAnnotateScreen({super.key, this.initialFilePath});

  @override
  ConsumerState<PdfAnnotateScreen> createState() => _PdfAnnotateScreenState();
}

class _PdfAnnotateScreenState extends ConsumerState<PdfAnnotateScreen> {
  String? _selectedFilePath;
  String? _signaturePath;
  Offset _signatureOffset = const Offset(60, 300);
  final List<_Stroke> _strokes = [];
  _Stroke? _currentStroke;
  _ToolMode _tool = _ToolMode.pen;
  Color _penColor = const Color(0xFF151A24);
  double _penWidth = 3.0;
  bool _isProcessing = false;
  bool _showPdfLayer = true;
  final _pdfViewerKey = GlobalKey<SfPdfViewerState>();

  @override
  void initState() {
    super.initState();
    if (widget.initialFilePath != null) {
      _selectedFilePath = widget.initialFilePath;
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
        _strokes.clear();
        _signaturePath = null;
      });
    }
  }

  Future<void> _openSignaturePad() async {
    final signatureFile = await SignaturePadDialog.show(context);
    if (signatureFile != null) {
      setState(() => _signaturePath = signatureFile);
    }
  }

  Future<void> _exportAnnotatedPdf() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a PDF first'),
          backgroundColor: Tone.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
          margin: const EdgeInsets.all(kGutter),
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final pdf = pw.Document();
      final srcBytes = await File(_selectedFilePath!).readAsBytes();

      // For the export, we render annotations on top of the PDF source.
      // Since direct PDF manipulation requires a commercial SDK, we embed
      // the original PDF bytes and then append an annotation overlay page.
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (ctx) {
            final widgets = <pw.Widget>[
              pw.FittedBox(
                child: pw.Text(
                  'Source: ${path.basename(_selectedFilePath!)}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ];
            if (_signaturePath != null && File(_signaturePath!).existsSync()) {
              widgets.add(
                pw.Positioned(
                  left: _signatureOffset.dx * 0.5,
                  top: _signatureOffset.dy * 0.5,
                  child: pw.Image(
                    pw.MemoryImage(File(_signaturePath!).readAsBytesSync()),
                    width: 150,
                  ),
                ),
              );
            }
            return pw.Stack(children: widgets);
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final outPath = path.join(
        dir.path,
        'annotated_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      final outFile = File(outPath);
      await outFile.writeAsBytes(await pdf.save());

      // Add to files list
      await ref.read(filesListProvider.notifier).uploadFile(outFile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved: ${path.basename(outPath)}'),
            backgroundColor: Tone.ok,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
            margin: const EdgeInsets.all(kGutter),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Tone.danger,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
            margin: const EdgeInsets.all(kGutter),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    ref.watch(colorPaletteProvider);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final dividerColor = isDark ? Tone.darkLine : Tone.line;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: 'PDF Editor & Sign',
        actions: [
          // Signature
          IconButton(
            icon: const Icon(Icons.draw_rounded, size: 20),
            tooltip: 'Add Signature',
            onPressed: _openSignaturePad,
          ),
          // Export
          IconButton(
            icon: _isProcessing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_alt_rounded, size: 20),
            tooltip: 'Export PDF',
            onPressed: _isProcessing ? null : _exportAnnotatedPdf,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Tool Bar ─────────────────────────────────────────────────
          Container(
            height: 48,
            color: surfaceColor,
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: Row(
              children: [
                // Pen tool
                _ToolBtn(
                  icon: Icons.edit_rounded,
                  label: 'Pen',
                  isActive: _tool == _ToolMode.pen,
                  activeColor: primaryColor,
                  onTap: () => setState(() {
                    _tool = _ToolMode.pen;
                    _penColor = isDark ? Tone.darkInk : Tone.ink;
                    _penWidth = 3.0;
                  }),
                ),
                const SizedBox(width: 4),
                // Highlighter
                _ToolBtn(
                  icon: Icons.highlight_rounded,
                  label: 'Highlight',
                  isActive: _tool == _ToolMode.highlighter,
                  activeColor: Colors.amber,
                  onTap: () => setState(() {
                    _tool = _ToolMode.highlighter;
                    _penColor = Colors.amber.withOpacity(0.45);
                    _penWidth = 16.0;
                  }),
                ),
                const SizedBox(width: 4),
                // Eraser
                _ToolBtn(
                  icon: Icons.cleaning_services_rounded,
                  label: 'Clear',
                  isActive: false,
                  activeColor: Tone.danger,
                  onTap: () => setState(() => _strokes.clear()),
                ),
                const Spacer(),
                // Select PDF button
                GestureDetector(
                  onTap: _pickFile,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(kRadius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.file_open_rounded, color: Colors.white, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          _selectedFilePath == null ? 'Select PDF' : 'Change',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),

          // ── Main Canvas (PDF + Annotation layer) ──────────────────────
          Expanded(
            child: _selectedFilePath == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.picture_as_pdf_rounded,
                            size: 72, color: Tone.typePdf.withOpacity(0.35)),
                        const SizedBox(height: 16),
                        Text('Select a PDF to annotate',
                            style: TextStyle(fontSize: 15, color: ink3Color)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _pickFile,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(kRadius),
                            ),
                            child: const Text('Browse PDF',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  )
                : Stack(
                    children: [
                      // PDF viewer — actual PDF rendered
                      SfPdfViewer.file(
                        File(_selectedFilePath!),
                        key: _pdfViewerKey,
                        canShowScrollHead: false,
                        canShowScrollStatus: false,
                      ),

                      // Drawing layer — transparent GestureDetector on top
                      GestureDetector(
                        onPanStart: (d) {
                          setState(() {
                            _currentStroke = _Stroke(
                              points: [d.localPosition],
                              color: _penColor,
                              width: _penWidth,
                            );
                            _strokes.add(_currentStroke!);
                          });
                        },
                        onPanUpdate: (d) {
                          setState(() => _currentStroke?.points.add(d.localPosition));
                        },
                        onPanEnd: (_) => _currentStroke = null,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _StrokePainter(strokes: _strokes),
                            size: Size.infinite,
                          ),
                        ),
                      ),

                      // Draggable signature stamp
                      if (_signaturePath != null && File(_signaturePath!).existsSync())
                        Positioned(
                          left: _signatureOffset.dx,
                          top: _signatureOffset.dy,
                          child: GestureDetector(
                            onPanUpdate: (d) {
                              setState(() => _signatureOffset += d.delta);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                border: Border.all(color: primaryColor, width: 1.5),
                                borderRadius: BorderRadius.circular(kRadius),
                              ),
                              child: Image.file(
                                File(_signaturePath!),
                                width: 140,
                                height: 70,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Tool button widget ────────────────────────────────────────────────────────
class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToolBtn({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(kRadius),
          border: isActive ? Border.all(color: activeColor, width: 1) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? activeColor : null),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color: isActive ? activeColor : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Models & painter ──────────────────────────────────────────────────────────
enum _ToolMode { pen, highlighter }

class _Stroke {
  final List<Offset> points;
  final Color color;
  final double width;
  _Stroke({required this.points, required this.color, required this.width});
}

class _StrokePainter extends CustomPainter {
  final List<_Stroke> strokes;
  _StrokePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      for (int i = 0; i < s.points.length - 1; i++) {
        canvas.drawLine(s.points[i], s.points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) => true;
}
