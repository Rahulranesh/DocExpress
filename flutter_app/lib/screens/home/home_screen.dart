import 'dart:io';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/premium_provider.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../services/analytics_service.dart';
import '../../services/app_update_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/in_app_update_sheet.dart';
import '../../widgets/instrument_widgets.dart';
import '../../widgets/native_ad_card.dart';
import '../../widgets/pro_paywall_modal.dart';
import '../../widgets/whats_new_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  int _selectedTypeIndex = 0;
  bool _dataLoaded = false;
  String _searchFilter = '';
  Timer? _debounceTimer;

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _searchFilter = query);
        AnalyticsService.instance.logSearch(query);
      }
    });
  }

  Future<void> _deleteFile(FileModel file) async {
    final ok = await ref.read(filesListProvider.notifier).deleteFile(file.id);
    if (!mounted) return;
    _showSnackBar(ok ? 'Deleted ${file.originalName}' : 'Failed to delete', isSuccess: ok);
  }

  void _shareFile(FileModel file) {
    final ext = file.extension ?? file.filename.split('.').last;
    AnalyticsService.instance.logFileShared(ext);
    Share.shareXFiles([XFile(file.storagePath)], text: file.originalName);
  }

  List<Map<String, dynamic>> _getTypeFilters(WidgetRef ref) {
    return [
      {'label': ref.tr('filter_all'), 'icon': Icons.folder_open_rounded, 'exts': null},
      {'label': ref.tr('filter_pdf'), 'icon': Icons.picture_as_pdf_rounded, 'exts': ['pdf']},
      {'label': ref.tr('filter_word'), 'icon': Icons.description_rounded, 'exts': ['doc', 'docx', 'txt', 'rtf']},
      {'label': ref.tr('filter_excel'), 'icon': Icons.table_chart_rounded, 'exts': ['xls', 'xlsx', 'csv']},
      {'label': ref.tr('filter_slides'), 'icon': Icons.slideshow_rounded, 'exts': ['ppt', 'pptx']},
    ];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dataLoaded) {
        setState(() => _dataLoaded = true);
        _loadData();
        _checkUpdatesAndAnnouncements();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      ref.read(filesListProvider.notifier).loadFiles(refresh: true),
      ref.refresh(recentJobsProvider.future),
      ref.refresh(fileStatsProvider.future),
      ref.read(notesListProvider.notifier).loadNotes(refresh: true),
    ]);
  }

  /// Automated, non-blocking App Update Checker & "What's New" announcement check
  Future<void> _checkUpdatesAndAnnouncements() async {
    // Wait for the UI layout to settle smoothly
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    // 1. Check if user launched after updating to a new version ("What's New" sheet)
    final shouldShowWhatsNew = await AppUpdateService.instance.shouldShowWhatsNew();
    if (shouldShowWhatsNew && mounted) {
      await WhatsNewSheet.show(context);
      return;
    }

    // 2. Automated Live Store Version check (throttled to 24 hours if previously dismissed)
    final updateResult = await AppUpdateService.instance.checkForUpdate();
    if (updateResult.isUpdateAvailable && mounted) {
      await AppUpdateSheet.show(context, updateResult);
    }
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

  Future<void> _pickAndImportFile({List<String>? allowedExtensions, required String typeLabel}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: allowedExtensions != null ? FileType.custom : FileType.any,
        allowedExtensions: allowedExtensions,
      );

      if (result != null && result.files.isNotEmpty && result.files.first.path != null) {
        final pickedFile = File(result.files.first.path!);
        final uploadedModel = await ref.read(filesListProvider.notifier).uploadFile(pickedFile);
        if (uploadedModel != null) {
          final ext = uploadedModel.extension ?? uploadedModel.filename.split('.').last;
          AnalyticsService.instance.logFileImported(
            fileExtension: ext,
            fileSizeBytes: uploadedModel.size,
          );
          await _loadData();
          _showSnackBar('Imported ${uploadedModel.originalName} successfully', isSuccess: true);
        } else {
          _showSnackBar('Failed to save selected file', isSuccess: false);
        }
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      _showSnackBar('Error importing file: $e', isSuccess: false);
    }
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
    final user = ref.watch(currentUserProvider);
    ref.watch(colorPaletteProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    final hour = DateTime.now().hour;
    final greetingTime = hour < 12 ? ref.tr('good_morning') : hour < 17 ? ref.tr('good_afternoon') : ref.tr('good_evening');
    final userName = user?.name.split(' ').first ?? ref.tr('user');

    final filesState = ref.watch(filesListProvider);
    final notesState = ref.watch(notesListProvider);
    final premiumState = ref.watch(premiumProvider);
    final isPro = premiumState.isPro;
    final usedTodayCount = premiumState.usageMap.values.fold<int>(0, (a, b) => a + b);

    final totalStorageBytes = filesState.files.fold<int>(0, (sum, f) => sum + f.size);
    final typeFilters = _getTypeFilters(ref);

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        showBottomBorder: true,
        titleWidget: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLogoIcon(size: 24),
                const SizedBox(width: 8),
                Text(
                  ref.tr('app_title'),
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w800,
                    color: inkColor,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(kRadius),
                  ),
                  child: Text(
                    ref.tr('badge_offline'),
                    style: TextStyle(
                      fontSize: 8.0,
                      fontWeight: FontWeight.w800,
                      color: primaryColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              ref.tr('app_subtitle'),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                color: ink2Color,
                letterSpacing: -0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          // 🌙 Moon Emoji / Light-Dark Toggle Button
          GestureDetector(
            onTap: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF222734) : const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: Text(
                isDark ? '☀️' : '🌙',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // 👑 Upgrade Premium Button (Android only; iOS is 100% free with all PRO features unlocked)
          if (!Platform.isIOS) ...[
            GestureDetector(
              onTap: () => _showUpgradePremiumModal(context),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                  ),
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF8C00).withOpacity(0.35),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('👑', style: TextStyle(fontSize: 9)),
                    SizedBox(width: 2),
                    Text(
                      'PRO',
                      style: TextStyle(
                        fontSize: 9.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // User Profile Avatar Circle
          GestureDetector(
            onTap: () => context.push('/settings/profile'),
            child: Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, primaryColor.withOpacity(0.8)],
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: primaryColor,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Top Greeting Header & Quick Metrics ─────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            hour < 18 ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                            size: 14,
                            color: Tone.warn,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            greetingTime,
                            style: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w400,
                              color: ink2Color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userName,
                        style: TextStyle(
                          fontSize: 24,
                          height: 28 / 24,
                          letterSpacing: -0.5,
                          fontWeight: FontWeight.w600,
                          color: inkColor,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Quick Feature & Metric Banner Cards (Generated assets)
                      Row(
                        children: [
                          Expanded(
                            child: _buildImageBannerCard(
                              imagePath: 'assets/images/banner_scan.png',
                              tag: 'SCAN',
                              tagColor: const Color(0xFF00E676),
                              title: ref.tr('storage_used'),
                              value: _formatBytes(totalStorageBytes),
                              onTap: () {
                                AnalyticsService.instance.logBannerClicked('SCAN');
                                context.openScan();
                              },
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 0), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildImageBannerCard(
                              imagePath: 'assets/images/banner_pdf.png',
                              tag: 'STUDIO',
                              tagColor: const Color(0xFFB388FF),
                              title: ref.tr('total_files'),
                              value: '${filesState.files.length} ${ref.tr('items')}',
                              onTap: () {
                                AnalyticsService.instance.logBannerClicked('STUDIO');
                                context.go('/convert');
                              },
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 60), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildImageBannerCard(
                              imagePath: 'assets/images/banner_ai.png',
                              tag: 'DOC AI',
                              tagColor: const Color(0xFFFFAB40),
                              title: ref.tr('notes'),
                              value: '${notesState.notes.length} ${ref.tr('saved')}',
                              onTap: () {
                                AnalyticsService.instance.logBannerClicked('DOC_AI');
                                context.go('/notes');
                              },
                              isDark: isDark,
                            ).animate().fadeIn(delay: const Duration(milliseconds: 120), duration: 200.ms).slideX(begin: -0.04, duration: 200.ms),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Universal Search Bar with Camera Scan action
                      Row(
                        children: [
                          Expanded(
                            child: InstrumentSearchBar(
                              controller: _searchController,
                              hintText: ref.tr('search_hint'),
                              onChanged: _onSearchChanged,
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => context.openScan(),
                            borderRadius: BorderRadius.circular(kRadius),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(kRadius),
                              ),
                              child: const Icon(
                                Icons.center_focus_strong_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Type Filter Chips with Phone File Picker Action ────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: kGutter),
                    itemCount: typeFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final item = typeFilters[index];
                      final isSelected = _selectedTypeIndex == index;
                      final label = item['label'] as String;
                      final icon = item['icon'] as IconData;
                      final exts = item['exts'] as List<String>?;

                      return GestureDetector(
                        onTap: () async {
                          setState(() => _selectedTypeIndex = index);
                          if (index == 0) return;
                          await _pickAndImportFile(
                            allowedExtensions: exts,
                            typeLabel: label,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : (isDark ? Tone.darkSurface : Tone.surface),
                            borderRadius: BorderRadius.circular(kRadius),
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: isDark ? Tone.darkLine : Tone.line,
                                    width: 1.0,
                                  ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                icon,
                                size: 15,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? Tone.darkInk2 : Tone.ink2),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark ? Tone.darkInk : Tone.ink),
                                ),
                              ),
                              if (index > 0) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 13,
                                  color: isSelected
                                      ? Colors.white.withOpacity(0.8)
                                      : ink3Color,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // ── Campaign Welcome Offer Banner (Android Free Users Only) ─────────
              if (!isPro && !Platform.isIOS)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: GestureDetector(
                      onTap: () {
                        AnalyticsService.instance.logCampaignOfferClicked('home_welcome_banner');
                        _showUpgradePremiumModal(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [const Color(0xFF1F2433), const Color(0xFF171B26)]
                                : [primaryColor.withOpacity(0.10), const Color(0xFFFFF8EB)],
                          ),
                          borderRadius: BorderRadius.circular(kRadius),
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withOpacity(0.45),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFB300), Color(0xFFFF6D00)],
                                ),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.workspace_premium_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF59E0B),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'SPECIAL OFFER',
                                          style: TextStyle(
                                            fontSize: 8.0,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '7-Day Free PRO Trial',
                                          style: TextStyle(
                                            fontSize: 13.0,
                                            fontWeight: FontWeight.w800,
                                            color: inkColor,
                                            letterSpacing: -0.2,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    usedTodayCount > 0
                                        ? '$usedTodayCount free tool actions used today • Unlock Unlimited'
                                        : 'Unlimited PDF tools, AI OCR & 0 Ads • Cancel anytime',
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.w500,
                                      color: ink2Color,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: const Text(
                                'Try Free',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // ── Tools Section ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 18, kGutter, 8),
                  child: Row(
                    children: [
                      Text(
                        ref.tr('tools'),
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                          color: inkColor,
                          letterSpacing: -0.17,
                        ),
                      ),
                      if (!Platform.isIOS) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: isPro
                                ? const Color(0xFF10B981).withOpacity(0.14)
                                : primaryColor.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            isPro ? 'PRO UNLIMITED' : '3 Free / Tool Daily',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: isPro ? const Color(0xFF10B981) : primaryColor,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.goToConvert(),
                        child: Text(
                          ref.tr('all_tools'),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tool Grid in bordered group
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: kGutter),
                sliver: SliverToBoxAdapter(
                  child: ListGroup(
                    children: [
                      _buildToolRow(
                        context,
                        title1: ref.tr('tool_scan'),
                        sub1: ref.tr('tool_scan_sub'),
                        ext1: 'pdf',
                        icon1: Icons.document_scanner_rounded,
                        onTap1: () {
                          AnalyticsService.instance.logToolOpened('scan_document');
                          context.openScan();
                        },
                        title2: ref.tr('tool_note'),
                        sub2: ref.tr('tool_note_sub'),
                        ext2: 'doc',
                        icon2: Icons.edit_note_rounded,
                        onTap2: () {
                          AnalyticsService.instance.logToolOpened('note_editor');
                          context.openNoteEditor();
                        },
                        isDark: isDark,
                      ),
                      _buildToolRow(
                        context,
                        title1: ref.tr('tool_img_pdf'),
                        sub1: ref.tr('tool_img_pdf_sub'),
                        ext1: 'pdf',
                        icon1: Icons.picture_as_pdf_rounded,
                        onTap1: () {
                          AnalyticsService.instance.logToolOpened('image_to_pdf');
                          context.openImageToPdf();
                        },
                        title2: ref.tr('tool_compress'),
                        sub2: ref.tr('tool_compress_sub'),
                        ext2: 'pdf',
                        icon2: Icons.compress_rounded,
                        onTap2: () {
                          AnalyticsService.instance.logToolOpened('compress_pdf');
                          context.openCompressPdf();
                        },
                        isDark: isDark,
                      ),
                      _buildToolRow(
                        context,
                        title1: ref.tr('tool_merge'),
                        sub1: ref.tr('tool_merge_sub'),
                        ext1: 'pdf',
                        icon1: Icons.merge_type_rounded,
                        onTap1: () {
                          AnalyticsService.instance.logToolOpened('pdf_merge');
                          context.openPdfMerge();
                        },
                        title2: ref.tr('tool_split'),
                        sub2: ref.tr('tool_split_sub'),
                        ext2: 'ppt',
                        icon2: Icons.call_split_rounded,
                        onTap2: () {
                          AnalyticsService.instance.logToolOpened('pdf_split');
                          context.openPdfSplit();
                        },
                        isDark: isDark,
                      ),
                      _buildToolRow(
                        context,
                        title1: 'PDF Sign & Edit',
                        sub1: 'Draw, highlight & sign',
                        ext1: 'pdf',
                        icon1: Icons.draw_rounded,
                        onTap1: () {
                          AnalyticsService.instance.logToolOpened('pdf_annotate');
                          context.openPdfAnnotate();
                        },
                        title2: ref.tr('tool_reorder'),
                        sub2: ref.tr('tool_reorder_sub'),
                        ext2: 'doc',
                        icon2: Icons.swap_vert_rounded,
                        onTap2: () {
                          AnalyticsService.instance.logToolOpened('pdf_reorder');
                          context.openPdfReorder();
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Native Ad Slot (Android Free Users) ───────────────────
              if (!isPro && !Platform.isIOS)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: NativeAdCard(),
                  ),
                ),

              // ── Recent Section ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 8),
                  child: Row(
                    children: [
                      Text(
                        ref.tr('recent_activity'),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: inkColor,
                          letterSpacing: -0.17,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.goToJobs(),
                        child: Text(
                          ref.tr('see_all'),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: ink3Color,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Recent List Group
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: kGutter),
                sliver: SliverToBoxAdapter(
                  child: _buildRecentFilesGroup(context, isDark, filesState.files, typeFilters),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageBannerCard({
    required String imagePath,
    required String tag,
    required Color tagColor,
    required String title,
    required String value,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.14) : Colors.black.withOpacity(0.08),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image Asset
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: tagColor.withOpacity(0.15),
                  child: Center(
                    child: Icon(Icons.style_outlined, color: tagColor, size: 24),
                  ),
                );
              },
            ),

            // Gradient Overlay for pristine text readability
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.55),
                    Colors.black.withOpacity(0.90),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),

            // Text & Tag Content
            Padding(
              padding: const EdgeInsets.all(9.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Tag Pill
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: tagColor.withOpacity(0.90),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: tagColor.withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        tag.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),

                  // Bottom Text Labels
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                          shadows: [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.92),
                          letterSpacing: -0.1,
                          shadows: const [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolRow(
    BuildContext context, {
    required String title1,
    required String sub1,
    required String ext1,
    required IconData? icon1,
    required VoidCallback onTap1,
    required String title2,
    required String sub2,
    required String ext2,
    required IconData? icon2,
    required VoidCallback onTap2,
    required bool isDark,
  }) {
    final dividerLine = isDark ? Tone.darkLine : Tone.line;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: _buildToolCell(
              title: title1,
              subtitle: sub1,
              ext: ext1,
              icon: icon1,
              onTap: onTap1,
              isDark: isDark,
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: dividerLine),
          Expanded(
            child: _buildToolCell(
              title: title2,
              subtitle: sub2,
              ext: ext2,
              icon: icon2,
              onTap: onTap2,
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCell({
    required String title,
    required String subtitle,
    required String ext,
    IconData? icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kPad),
        child: Row(
          children: [
            TypeMark(extension: ext, isDense: true, icon: icon),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: inkColor,
                      letterSpacing: -0.11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w400,
                      color: ink3Color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentFilesGroup(
    BuildContext context,
    bool isDark,
    List<FileModel> allFiles,
    List<Map<String, dynamic>> typeFilters,
  ) {
    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    var filteredFiles = allFiles;

    final currentFilter = typeFilters[_selectedTypeIndex];
    final exts = currentFilter['exts'] as List<String>?;

    if (exts != null && exts.isNotEmpty) {
      filteredFiles = filteredFiles.where((f) {
        final ext = (f.extension ?? f.filename.split('.').last).toLowerCase();
        return exts.contains(ext);
      }).toList();
    }

    if (_searchFilter.isNotEmpty) {
      filteredFiles = filteredFiles.where((f) {
        return f.originalName.toLowerCase().contains(_searchFilter) ||
            f.filename.toLowerCase().contains(_searchFilter);
      }).toList();
    }

    if (filteredFiles.isEmpty) {
      return ListGroup(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.note_add_outlined, size: 32, color: ink3Color),
                  const SizedBox(height: 8),
                  Text(
                    ref.tr('no_documents'),
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: inkColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ref.tr('tap_to_import'),
                    style: TextStyle(fontSize: 11.5, color: ink3Color),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final recentList = filteredFiles.take(5).toList();
    return ListGroup(
      children: recentList.map((file) {
        final fileName = file.originalName.isNotEmpty ? file.originalName : file.filename;
        final ext = (file.extension ?? (fileName.contains('.') ? fileName.split('.').last : 'pdf')).toLowerCase();
        final subtitle = '${_formatBytes(file.size)} • ${_formatDate(file.updatedAt)}';

        return Slidable(
          key: ValueKey(file.id),
          endActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.28,
            children: [
              SlidableAction(
                onPressed: (_) => _deleteFile(file),
                backgroundColor: Tone.danger,
                foregroundColor: Colors.white,
                icon: Icons.delete_outline_rounded,
                label: 'Delete',
                borderRadius: BorderRadius.circular(kRadius),
              ),
            ],
          ),
          startActionPane: ActionPane(
            motion: const DrawerMotion(),
            extentRatio: 0.28,
            children: [
              SlidableAction(
                onPressed: (_) => _shareFile(file),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                icon: Icons.share_outlined,
                label: 'Share',
                borderRadius: BorderRadius.circular(kRadius),
              ),
            ],
          ),
          child: InkWell(
          onTap: () async {
            if (file.storagePath.isNotEmpty && await File(file.storagePath).exists()) {
              await OpenFilex.open(file.storagePath);
            } else {
              _showSnackBar('File location not found on device', isSuccess: false);
            }
          },
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: Row(
              children: [
                TypeMark(extension: ext),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: inkColor,
                          letterSpacing: -0.11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: ink3Color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, size: 18, color: ink3Color),
                  onSelected: (val) async {
                    if (val == 'open') {
                      if (file.storagePath.isNotEmpty && await File(file.storagePath).exists()) {
                        await OpenFilex.open(file.storagePath);
                      }
                    } else if (val == 'share') {
                      if (file.storagePath.isNotEmpty && await File(file.storagePath).exists()) {
                        await Share.shareXFiles([XFile(file.storagePath)], text: fileName);
                      }
                    } else if (val == 'delete') {
                      await ref.read(filesListProvider.notifier).deleteFile(file.id);
                      await _loadData();
                      _showSnackBar('File deleted', isSuccess: true);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'open', child: Text('Open')),
                    const PopupMenuItem(value: 'share', child: Text('Share')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  void _showUpgradePremiumModal(BuildContext context) {
    if (Platform.isIOS) return;
    DocExpressProPaywallModal.show(context);
  }
}
