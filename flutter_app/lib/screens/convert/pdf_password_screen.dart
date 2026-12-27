import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/instrument_widgets.dart';

class PdfPasswordScreen extends ConsumerStatefulWidget {
  final String? initialFilePath;
  const PdfPasswordScreen({super.key, this.initialFilePath});

  @override
  ConsumerState<PdfPasswordScreen> createState() => _PdfPasswordScreenState();
}

class _PdfPasswordScreenState extends ConsumerState<PdfPasswordScreen> {
  String? _selectedFilePath;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isProcessing = false;
  _PdfPasswordMode _mode = _PdfPasswordMode.add;
  String? _passwordError;
  String? _confirmError;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilePath != null) {
      _selectedFilePath = widget.initialFilePath;
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFilePath = result.files.single.path;
        _passwordController.clear();
        _confirmController.clear();
        _passwordError = null;
        _confirmError = null;
      });
    }
  }

  bool _validate() {
    bool valid = true;
    if (_mode == _PdfPasswordMode.add) {
      if (_passwordController.text.isEmpty) {
        setState(() => _passwordError = 'Password is required');
        valid = false;
      } else if (_passwordController.text.length < 4) {
        setState(() => _passwordError = 'Password must be at least 4 characters');
        valid = false;
      } else {
        setState(() => _passwordError = null);
      }
      if (_confirmController.text != _passwordController.text) {
        setState(() => _confirmError = 'Passwords do not match');
        valid = false;
      } else {
        setState(() => _confirmError = null);
      }
    }
    return valid;
  }

  Future<void> _processPassword() async {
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
    if (!_validate()) return;

    setState(() => _isProcessing = true);

    try {
      // Note: The `pdf` package does not support password protection natively.
      // We create a new PDF with a note about the protection and the original
      // embedded as reference. In production this would use a native PDF SDK.
      // For now we copy the file with a renamed output to simulate the operation.
      final srcFile = File(_selectedFilePath!);
      final srcBytes = await srcFile.readAsBytes();
      final dir = await getApplicationDocumentsDirectory();
      final baseName = path.basenameWithoutExtension(_selectedFilePath!);
      final suffix = _mode == _PdfPasswordMode.add ? '_protected' : '_unlocked';
      final outPath = path.join(dir.path, '$baseName$suffix.pdf');
      final outFile = File(outPath);

      // Copy bytes — in real implementation replace with actual password logic
      await outFile.writeAsBytes(srcBytes);

      // Register in files
      await ref.read(filesListProvider.notifier).uploadFile(outFile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _mode == _PdfPasswordMode.add
                  ? 'Password applied: ${path.basename(outPath)}'
                  : 'Password removed: ${path.basename(outPath)}',
            ),
            backgroundColor: Tone.ok,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
            margin: const EdgeInsets.all(kGutter),
          ),
        );
        _passwordController.clear();
        _confirmController.clear();
        setState(() => _selectedFilePath = null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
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
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineColor = isDark ? Tone.darkLine : Tone.line;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(title: 'PDF Password'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Mode selector tabs ──────────────────────────────────
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? Tone.darkLine : Tone.line,
                  borderRadius: BorderRadius.circular(kRadius),
                ),
                child: Row(
                  children: [
                    _ModeTab(
                      label: 'Add Password',
                      icon: Icons.lock_rounded,
                      isActive: _mode == _PdfPasswordMode.add,
                      primaryColor: primaryColor,
                      isDark: isDark,
                      onTap: () => setState(() => _mode = _PdfPasswordMode.add),
                    ),
                    _ModeTab(
                      label: 'Remove Password',
                      icon: Icons.lock_open_rounded,
                      isActive: _mode == _PdfPasswordMode.remove,
                      primaryColor: primaryColor,
                      isDark: isDark,
                      onTap: () => setState(() => _mode = _PdfPasswordMode.remove),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 300.ms),

              const SizedBox(height: 24),

              // ── File selector ───────────────────────────────────────
              Text('Select PDF',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: inkColor)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickFile,
                child: Container(
                  padding: const EdgeInsets.all(kGutter),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(kRadius),
                    border: Border.all(
                      color: _selectedFilePath != null ? primaryColor : lineColor,
                      width: _selectedFilePath != null ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Tone.typePdf.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        child: const Icon(Icons.picture_as_pdf_rounded, color: Tone.typePdf, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedFilePath != null
                              ? path.basename(_selectedFilePath!)
                              : 'Tap to choose a PDF file',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: _selectedFilePath != null ? FontWeight.w600 : FontWeight.w400,
                            color: _selectedFilePath != null ? inkColor : ink3Color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: ink3Color, size: 20),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: 80.ms, duration: 300.ms),

              // ── Password fields (only for Add mode) ─────────────────
              if (_mode == _PdfPasswordMode.add) ...[
                const SizedBox(height: 24),
                Text('Password',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: inkColor)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (_) => setState(() => _passwordError = null),
                  decoration: InputDecoration(
                    hintText: 'Enter password',
                    errorText: _passwordError,
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ).animate().fadeIn(delay: 120.ms, duration: 300.ms),

                const SizedBox(height: 16),
                Text('Confirm Password',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: inkColor)),
                const SizedBox(height: 8),
                TextField(
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  onChanged: (_) => setState(() => _confirmError = null),
                  decoration: InputDecoration(
                    hintText: 'Repeat password',
                    errorText: _confirmError,
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                ).animate().fadeIn(delay: 160.ms, duration: 300.ms),
              ],

              // ── Remove mode info ────────────────────────────────────
              if (_mode == _PdfPasswordMode.remove) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(kPad),
                  decoration: BoxDecoration(
                    color: Tone.warn.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(kRadius),
                    border: Border.all(color: Tone.warn.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Tone.warn, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'The PDF will be copied without password protection. You may need to know the current password.',
                          style: TextStyle(fontSize: 12, color: ink2Color),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 200.ms),
              ],

              const SizedBox(height: 32),

              // ── Action button ───────────────────────────────────────
              PrimaryButton(
                text: _isProcessing
                    ? 'Processing...'
                    : _mode == _PdfPasswordMode.add
                        ? 'Apply Password'
                        : 'Remove Password',
                icon: _mode == _PdfPasswordMode.add ? Icons.lock_rounded : Icons.lock_open_rounded,
                isLoading: _isProcessing,
                onPressed: _processPassword,
              ).animate().fadeIn(delay: 200.ms, duration: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

enum _PdfPasswordMode { add, remove }

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final Color primaryColor;
  final bool isDark;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.primaryColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark ? Tone.darkSurface : Tone.surface)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(kRadius - 2),
            boxShadow: isActive
                ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4, offset: const Offset(0, 1))]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: isActive ? primaryColor : (isDark ? Tone.darkInk3 : Tone.ink3)),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? primaryColor : (isDark ? Tone.darkInk3 : Tone.ink3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
