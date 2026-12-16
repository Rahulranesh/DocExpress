import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../providers/premium_provider.dart';
import '../../services/app_update_service.dart';
import '../../widgets/in_app_update_sheet.dart';
import '../../widgets/instrument_widgets.dart';
import '../../widgets/whats_new_sheet.dart';
import '../../models/models.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final List<Map<String, dynamic>> _languages = const [
    {'name': 'English', 'native': 'English', 'available': true},
    {'name': 'Spanish', 'native': 'Español', 'available': true},
    {'name': 'French', 'native': 'Français', 'available': false},
    {'name': 'German', 'native': 'Deutsch', 'available': false},
    {'name': 'Hindi', 'native': 'हिन्दी', 'available': false},
    {'name': 'Japanese', 'native': '日本語', 'available': false},
    {'name': 'Chinese', 'native': '中文', 'available': false},
  ];

  final List<Map<String, String>> _saveFolders = const [
    {'name': 'App Documents', 'path': 'app_documents'},
    {'name': 'Downloads', 'path': 'downloads'},
    {'name': 'Docxpress Folder', 'path': 'docxpress'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appSettingsNotifierProvider.notifier).loadSettings();
      ref.read(filesListProvider.notifier).loadFiles();
    });
  }

  void _showSnackBar(String message, {bool isSuccess = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Tone.ok : Tone.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius),
        ),
        margin: const EdgeInsets.all(kGutter),
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider);
    final settings = ref.watch(appSettingsNotifierProvider);
    final filesState = ref.watch(filesListProvider);
    ref.watch(colorPaletteProvider);

    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    final selectedLanguage = settings.language;
    final selectedSaveFolder = settings.storageLocation;

    final totalBytes =
        filesState.files.fold<int>(0, (sum, file) => sum + file.size);
    final formattedStorage = _formatBytes(totalBytes);

    return Scaffold(
      appBar: GrowwAppBar(
        title: ref.tr('settings_title'),
        onBackPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go(AppRoutes.home);
          }
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 80),
          children: [
            // ── You Header ───────────────────────────────────────────
            _CategoryHeader(ref.tr('cat_you'), isDark),
            ListGroup(
              children: [
                _SettingsRow(
                  label: ref.tr('label_name'),
                  value: user?.name.isNotEmpty == true ? user!.name : ref.tr('user'),
                  icon: Icons.person_outline_rounded,
                  iconColor: isDark ? Tone.darkTypeDoc : Tone.typeDoc,
                  onTap: () => context.push('/settings/profile'),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_language'),
                  value: selectedLanguage,
                  icon: Icons.language_rounded,
                  iconColor: isDark ? Tone.darkTypeXls : Tone.typeXls,
                  onTap: () => _showLanguagePickerSheet(context, selectedLanguage),
                  isDark: isDark,
                ),
              ],
            ),

            // ── Appearance Header ─────────────────────────────────────
            _CategoryHeader(ref.tr('cat_appearance'), isDark),
            ListGroup(
              children: [
                SizedBox(
                  height: 48,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kPad),
                    child: Row(
                      children: [
                        Icon(
                          Icons.contrast_rounded,
                          size: 18,
                          color: isDark ? Tone.darkTypeImg : Tone.typeImg,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          ref.tr('label_theme'),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: inkColor,
                          ),
                        ),
                        const Spacer(),
                        _ThemeOption(
                          label: ref.tr('theme_light'),
                          isSelected: themeMode == ThemeMode.light,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeModeSetting.light),
                          isDark: isDark,
                        ),
                        const SizedBox(width: 8),
                        _ThemeOption(
                          label: ref.tr('theme_dark'),
                          isSelected: themeMode == ThemeMode.dark,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeModeSetting.dark),
                          isDark: isDark,
                        ),
                        const SizedBox(width: 8),
                        _ThemeOption(
                          label: ref.tr('theme_system'),
                          isSelected: themeMode == ThemeMode.system,
                          onTap: () => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeModeSetting.system),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
                _SettingsRow(
                  label: ref.tr('label_accent'),
                  value: AppTheme.colors.name,
                  icon: Icons.palette_outlined,
                  iconColor: isDark ? Tone.darkSignal : Tone.signal,
                  onTap: () {
                    final canChangeAccent = ref.read(premiumProvider.notifier).canChangeAccentColor();
                    if (!canChangeAccent) {
                      showUpgradePaywallSheet(context, toolKey: 'accents');
                      return;
                    }
                    _showAccentPickerSheet(context);
                  },
                  isDark: isDark,
                ),
              ],
            ),

            // ── Files Header ──────────────────────────────────────────
            _CategoryHeader(ref.tr('cat_files'), isDark),
            ListGroup(
              children: [
                _SettingsRow(
                  label: ref.tr('label_save_folder'),
                  value: selectedSaveFolder,
                  icon: Icons.folder_open_rounded,
                  iconColor: isDark ? Tone.darkTypePpt : Tone.typePpt,
                  onTap: () => _showSaveFolderPickerSheet(context, selectedSaveFolder),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_storage_used'),
                  value: formattedStorage,
                  icon: Icons.sd_storage_outlined,
                  iconColor: isDark ? Tone.darkTypePdf : Tone.typePdf,
                  onTap: () => _showStorageBreakdownSheet(context, filesState.files),
                  isDark: isDark,
                ),
              ],
            ),

            // ── About Header ──────────────────────────────────────────
            _CategoryHeader(ref.tr('cat_about'), isDark),
            ListGroup(
              children: [
                _SettingsRow(
                  label: 'Check for Updates',
                  icon: Icons.system_update_alt_rounded,
                  iconColor: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
                  onTap: () => _handleManualUpdateCheck(context),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: "What's New in Docxpress",
                  icon: Icons.auto_awesome_rounded,
                  iconColor: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                  onTap: () => WhatsNewSheet.show(context, force: true),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_privacy'),
                  icon: Icons.privacy_tip_outlined,
                  iconColor: isDark ? Tone.darkTypeDoc : Tone.typeDoc,
                  onTap: () => _showPrivacyPolicyModal(context),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_terms'),
                  icon: Icons.description_outlined,
                  iconColor: isDark ? Tone.darkTypeXls : Tone.typeXls,
                  onTap: () => _showTermsOfUseModal(context),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_contact'),
                  icon: Icons.mail_outline_rounded,
                  iconColor: isDark ? Tone.darkTypePpt : Tone.typePpt,
                  onTap: () => _showContactSupportSheet(context),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: ref.tr('label_rate'),
                  icon: Icons.star_outline_rounded,
                  iconColor: Tone.warn,
                  onTap: () => _showRateAppDialog(context),
                  isDark: isDark,
                ),
                _SettingsRow(
                  label: 'View Onboarding Guide',
                  icon: Icons.explore_outlined,
                  iconColor: isDark ? Tone.darkSignal : Tone.signal,
                  onTap: () => context.go(AppRoutes.home),
                  isDark: isDark,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // ── Dynamic Version Footer ──────────────────────────────────
            FutureBuilder<PackageInfo>(
              future: AppUpdateService.instance.getPackageInfo(),
              builder: (context, snapshot) {
                final v = snapshot.data?.version ?? '1.0.16';
                final b = snapshot.data?.buildNumber ?? '31';
                return Center(
                  child: Text(
                    'Docxpress $v ($b)',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: ink3Color,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Language Sheet ───────────────────────────────────────────────────
  void _showLanguagePickerSheet(BuildContext context, String currentLanguage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ref.tr('select_language'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: inkColor),
                ),
                const SizedBox(height: 4),
                Text(
                  ref.tr('select_language_sub'),
                  style: TextStyle(fontSize: 11.5, color: ink3Color),
                ),
                const SizedBox(height: 16),
                ListGroup(
                  children: _languages.map((lang) {
                    final isSelected = currentLanguage == lang['name'];
                    final available = lang['available'] as bool;
                    
                    if (!available) {
                      return ListTile(
                        title: Text(lang['native'] as String,
                            style: TextStyle(color: isDark ? Tone.darkInk3 : Tone.ink3)),
                        subtitle: Text(lang['name'] as String,
                            style: TextStyle(fontSize: 11, color: isDark ? Tone.darkInk3 : Tone.ink3)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? Tone.darkLine : Tone.line,
                            borderRadius: BorderRadius.circular(kRadius),
                          ),
                          child: Text('Soon',
                              style: TextStyle(fontSize: 10, color: isDark ? Tone.darkInk3 : Tone.ink3,
                                  fontWeight: FontWeight.w600)),
                        ),
                        enabled: false,
                        onTap: null,
                      );
                    }

                    return ListTile(
                      title: Text(lang['native'] as String,
                          style: TextStyle(color: inkColor)),
                      subtitle: Text(lang['name'] as String,
                          style: TextStyle(fontSize: 11, color: ink3Color)),
                      trailing: isSelected 
                          ? Icon(Icons.check_rounded, size: 16, color: Theme.of(context).colorScheme.primary) 
                          : null,
                      onTap: () async {
                        final langName = lang['name'] as String;
                        await ref.read(appSettingsNotifierProvider.notifier).setLanguage(langName);
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSnackBar('$langName language applied');
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Accent Color Sheet ───────────────────────────────────────────────
  void _showAccentPickerSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ref.tr('label_accent'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: inkColor),
                ),
                const SizedBox(height: 4),
                Text(
                  'Changes links, buttons, and active indicators.',
                  style: TextStyle(fontSize: 11.5, color: ink3Color),
                ),
                const SizedBox(height: 16),
                ListGroup(
                  children: AppTheme.palettes.entries.map((entry) {
                    final paletteKey = entry.key;
                    final palette = entry.value;
                    final isSelected = AppTheme.currentPalette == paletteKey;

                    return InkWell(
                      onTap: () {
                        final canChangeAccent = ref.read(premiumProvider.notifier).canChangeAccentColor();
                        if (!canChangeAccent) {
                          Navigator.pop(context);
                          showUpgradePaywallSheet(context, toolKey: 'accents');
                          return;
                        }
                        ref
                            .read(colorPaletteProvider.notifier)
                            .setPalette(paletteKey);
                        Navigator.pop(context);
                      },
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: kPad),
                        child: Row(
                          children: [
                            Row(
                              children: [
                                Container(
                                    width: 14,
                                    height: 14,
                                    color: palette.primary),
                                Container(
                                    width: 14,
                                    height: 14,
                                    color: palette.wash),
                                Container(
                                    width: 14, height: 14, color: palette.ink),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Text(
                              palette.name,
                              style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: inkColor),
                            ),
                            const Spacer(),
                            if (paletteKey != ColorPalette.indigo && !ref.read(premiumProvider.notifier).canChangeAccentColor())
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                                  ),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('👑', style: TextStyle(fontSize: 9)),
                                    SizedBox(width: 2),
                                    Text(
                                      'PRO',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (isSelected)
                              Icon(Icons.check_rounded,
                                  size: 16, color: palette.primary),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Save Folder Sheet ────────────────────────────────────────────────
  void _showSaveFolderPickerSheet(BuildContext context, String currentFolder) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ref.tr('label_save_folder'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: inkColor),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select folder where exported documents will be saved',
                  style: TextStyle(fontSize: 11.5, color: ink3Color),
                ),
                const SizedBox(height: 16),
                ListGroup(
                  children: _saveFolders.map((folder) {
                    final isSelected = currentFolder == folder['name'];
                    return InkWell(
                      onTap: () async {
                        final folderName = folder['name']!;
                        await ref
                            .read(appSettingsNotifierProvider.notifier)
                            .updateStorageLocation(folderName);
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSnackBar('Save location updated to "$folderName"');
                        }
                      },
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: kPad),
                        child: Row(
                          children: [
                            Icon(Icons.folder_outlined,
                                size: 20,
                                color: isDark ? Tone.darkInk2 : Tone.ink2),
                            const SizedBox(width: 12),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  folder['name']!,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: inkColor,
                                  ),
                                ),
                                Text(
                                  folder['path']!,
                                  style: TextStyle(
                                      fontSize: 11, color: ink3Color),
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (isSelected)
                              Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Storage Breakdown Sheet ──────────────────────────────────────────
  void _showStorageBreakdownSheet(BuildContext context, List<FileModel> files) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    final pdfBytes = files.where((f) => f.isPdf).fold<int>(0, (s, f) => s + f.size);
    final imgBytes = files.where((f) => f.isImage).fold<int>(0, (s, f) => s + f.size);
    final docBytes = files.where((f) => f.isDocument || f.fileType == 'other').fold<int>(0, (s, f) => s + f.size);

    int cacheBytes = 0;
    try {
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        final entities = tempDir.listSync(recursive: true);
        for (final entity in entities) {
          if (entity is File) {
            cacheBytes += await entity.length();
          }
        }
      }
    } catch (_) {}

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ref.tr('label_storage_used'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: inkColor),
                ),
                const SizedBox(height: 4),
                Text(
                  'Local storage breakdown on your device',
                  style: TextStyle(fontSize: 11.5, color: ink3Color),
                ),
                const SizedBox(height: 16),
                ListGroup(
                  children: [
                    _buildStorageRow('PDF Documents', _formatBytes(pdfBytes),
                        Icons.picture_as_pdf_outlined, isDark),
                    _buildStorageRow(
                        'Images & Scans', _formatBytes(imgBytes), Icons.image_outlined, isDark),
                    _buildStorageRow('Office & Notes', _formatBytes(docBytes),
                        Icons.description_outlined, isDark),
                    _buildStorageRow(
                        'Temporary Cache', _formatBytes(cacheBytes), Icons.cached_rounded, isDark),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () async {
                      int freedBytes = cacheBytes;
                      try {
                        final tempDir = await getTemporaryDirectory();
                        if (await tempDir.exists()) {
                          final entities = tempDir.listSync();
                          for (final entity in entities) {
                            try {
                              await entity.delete(recursive: true);
                            } catch (_) {}
                          }
                        }
                        await ref.read(storageServiceProvider).clearCache('temp');
                      } catch (_) {}

                      if (context.mounted) {
                        Navigator.pop(context);
                        _showSnackBar('${ref.tr('clear_cache')} (${_formatBytes(freedBytes)} freed)');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? Tone.darkInk : Tone.ink,
                      foregroundColor: isDark ? Tone.darkCanvas : Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                    ),
                    child: Text(
                      ref.tr('clear_cache'),
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStorageRow(
      String label, String size, IconData icon, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: kPad),
      child: Row(
        children: [
          Icon(icon, size: 18, color: ink3Color),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: inkColor)),
          const Spacer(),
          Text(size,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ink3Color)),
        ],
      ),
    );
  }

  // ── Privacy Policy Modal ──────────────────────────────────────────────
  void _showPrivacyPolicyModal(BuildContext context) {
    _showDocumentModal(
      context,
      ref.tr('label_privacy'),
      'Docxpress respects your privacy. All your files, documents, scans, and notes are stored strictly on your local device. We do not collect, upload, or transmit any personal data, documents, or content to external servers. Your documents remain 100% private to you.',
    );
  }

  // ── Terms of Use Modal ────────────────────────────────────────────────
  void _showTermsOfUseModal(BuildContext context) {
    _showDocumentModal(
      context,
      ref.tr('label_terms'),
      'By using Docxpress, you agree to use the application for lawful document viewing, editing, conversion, and organization. Docxpress is provided "as is" without warranty. All processing occurs locally on your device.',
    );
  }

  void _showDocumentModal(
      BuildContext context, String title, String description) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 28,
                    height: 3,
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: inkColor),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: TextStyle(
                      fontSize: 13, height: 1.5, color: ink3Color),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                    ),
                    child: Text(ref.tr('got_it'),
                        style: const TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Contact Support Sheet ─────────────────────────────────────────────
  void _showContactSupportSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final feedbackController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 28,
                      height: 3,
                      decoration: BoxDecoration(
                        color: isDark ? Tone.darkLine : Tone.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ref.tr('contact_support_title'),
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: inkColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Send feedback or report an issue directly to our team',
                    style: TextStyle(fontSize: 11.5, color: ink3Color),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: feedbackController,
                    maxLines: 4,
                    style: TextStyle(fontSize: 13.5, color: inkColor),
                    decoration: InputDecoration(
                      hintText: 'Describe your issue or feedback here...',
                      hintStyle: TextStyle(fontSize: 12.5, color: ink3Color),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () async {
                        final text = feedbackController.text.trim();
                        if (text.isEmpty) return;
                        final storage = ref.read(storageServiceProvider);
                        final existing = await storage.getStringList('support_tickets');
                        await storage.saveStringList('support_tickets', [...existing, text]);
                        if (context.mounted) {
                          Navigator.pop(context);
                          _showSnackBar('Thank you! Support team notified.');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                      ),
                      child: Text(ref.tr('send_message'),
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Manual Store Update Check ──────────────────────────────────────────
  Future<void> _handleManualUpdateCheck(BuildContext context) async {
    _showSnackBar('Checking for updates...', isSuccess: true);
    final result = await AppUpdateService.instance.checkForUpdate(ignoreThrottle: true);
    if (!context.mounted) return;

    if (result.isUpdateAvailable) {
      await AppUpdateSheet.show(context, result);
    } else {
      _showSnackBar(
        "You're on the latest version! (Docxpress v${result.currentVersion})",
        isSuccess: true,
      );
    }
  }

  // ── Rate App Dialog ───────────────────────────────────────────────────
  void _showRateAppDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    int selectedStars = 5;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? Tone.darkSurface : Tone.surface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kRadius)),
            title: Text(ref.tr('rate_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'How would you rate your experience?',
                  style: TextStyle(fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starNum = index + 1;
                    return IconButton(
                      onPressed: () {
                        setDialogState(() {
                          selectedStars = starNum;
                        });
                      },
                      icon: Icon(
                        starNum <= selectedStars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: Tone.warn,
                        size: 32,
                      ),
                    );
                  }),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(ref.tr('cancel')),
              ),
              ElevatedButton(
                onPressed: () async {
                  final storage = ref.read(storageServiceProvider);
                  await storage.saveInt('user_rating', selectedStars);
                  if (context.mounted) {
                    Navigator.pop(context);
                    _showSnackBar('Thank you for rating us $selectedStars stars!');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kRadius),
                  ),
                ),
                child: Text(ref.tr('submit')),
              ),
            ],
          );
        });
      },
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const _CategoryHeader(this.title, this.isDark);

  @override
  Widget build(BuildContext context) {
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6, top: 18),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: ink3Color,
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String? value;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback onTap;
  final bool isDark;

  const _SettingsRow({
    required this.label,
    this.value,
    this.icon,
    this.iconColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final defaultIconColor = isDark ? Tone.darkInk2 : Tone.ink2;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: kPad),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: iconColor ?? defaultIconColor,
              ),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: inkColor,
              ),
            ),
            const Spacer(),
            if (value != null)
              Text(
                value!,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: ink3Color,
                ),
              ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: ink3Color,
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _ThemeOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;
    final borderStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? inkColor : Colors.transparent,
          borderRadius: BorderRadius.circular(3.0),
          border:
              isSelected ? null : Border.all(color: borderStrong, width: 1.0),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? (isDark ? Tone.darkCanvas : Colors.white)
                : ink3Color,
          ),
        ),
      ),
    );
  }
}
