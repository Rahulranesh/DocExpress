import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/instrument_widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user?.name ?? 'User');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(authStateProvider.notifier)
          .updateName(_nameController.text.trim());

      if (mounted) {
        _showSnackBar(ref.tr('profile_updated'), isSuccess: true);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Failed to update name: $e', isSuccess: false);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Tone.ok : Tone.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    ref.watch(colorPaletteProvider);

    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final lineBorder = isDark ? Tone.darkLine : Tone.line;
    final markBg = isDark ? Tone.darkInk : Tone.ink;
    final letterColor = isDark ? Tone.darkCanvas : Colors.white;

    final nameStr = user?.name.isNotEmpty == true ? user!.name : ref.tr('user');
    final initialLetter = nameStr[0].toUpperCase();

    return Scaffold(
      appBar: GrowwAppBar(
        title: ref.tr('profile_title'),
        onBackPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go(AppRoutes.settings);
          }
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 40),
          child: Column(
            children: [
              // ── Avatar Header ─────────────────────────────────────
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: markBg,
                  borderRadius: BorderRadius.circular(kRadius),
                ),
                child: Center(
                  child: Text(
                    initialLetter,
                    style: TextStyle(
                      color: letterColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                nameStr,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: inkColor,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 24),
              
              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StatItem(label: 'Files', count: ref.watch(filesListProvider).files.length, inkColor: inkColor, ink3Color: ink3Color),
                  Container(width: 1, height: 24, color: lineBorder, margin: const EdgeInsets.symmetric(horizontal: 24)),
                  _StatItem(label: 'Notes', count: ref.watch(notesListProvider).notes.length, inkColor: inkColor, ink3Color: ink3Color),
                  Container(width: 1, height: 24, color: lineBorder, margin: const EdgeInsets.symmetric(horizontal: 24)),
                  _StatItem(label: 'Jobs', count: ref.watch(recentJobsProvider).valueOrNull?.length ?? 0, inkColor: inkColor, ink3Color: ink3Color),
                ],
              ),
              const SizedBox(height: 32),
              // ── Name Input Form ────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 6),
                      child: Text(
                        ref.tr('display_name').toUpperCase(),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: ink3Color,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    ListGroup(
                      padding: const EdgeInsets.all(16),
                      children: [
                        TextFormField(
                          controller: _nameController,
                          style: TextStyle(
                            fontSize: 14,
                            color: inkColor,
                          ),
                          decoration: InputDecoration(
                            labelText: ref.tr('label_name'),
                            labelStyle:
                                TextStyle(fontSize: 12.5, color: ink3Color),
                            prefixIcon: Icon(Icons.person_outline_rounded,
                                size: 18, color: ink3Color),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(kRadius),
                              borderSide:
                                  BorderSide(color: lineBorder, width: 1.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(kRadius),
                              borderSide:
                                  BorderSide(color: lineBorder, width: 1.0),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(kRadius),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    ref.tr('save_changes'),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _StatItem extends StatelessWidget {
  final String label;
  final int count;
  final Color inkColor;
  final Color ink3Color;

  const _StatItem({
    required this.label,
    required this.count,
    required this.inkColor,
    required this.ink3Color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: inkColor,
          ),
        )
            .animate(key: ValueKey(count))
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOut),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ink3Color,
          ),
        ),
      ],
    );
  }
}
