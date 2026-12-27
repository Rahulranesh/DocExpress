import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/instrument_widgets.dart';

class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _hasAttemptedLoad = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadJobsIfNeeded();
    });
  }

  void _loadJobsIfNeeded() {
    final jobsState = ref.read(jobsListProvider);
    if (!_hasAttemptedLoad || jobsState.error != null) {
      _hasAttemptedLoad = true;
      _loadJobs();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadJobs() async {
    await ref.read(jobsListProvider.notifier).loadJobs(refresh: true);
  }

  List<Job> _filterJobs(List<Job> jobs, JobStatus? statusFilter) {
    List<Job> list = List<Job>.from(jobs);

    if (_searchQuery.isNotEmpty) {
      list = list
          .where((j) =>
              j.type.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              j.typeLabel.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              j.id.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (statusFilter != null) {
      if (statusFilter == JobStatus.running) {
        list = list.where((j) => j.status.isInProgress).toList();
      } else {
        list = list.where((j) => j.status == statusFilter).toList();
      }
    }

    final mutableList = List<Job>.of(list, growable: true);
    mutableList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return mutableList;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);
    final jobsState = ref.watch(jobsListProvider);

    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 8),
              child: Row(
                children: [
                  Text(
                    ref.tr('history_title'),
                    style: TextStyle(
                      fontSize: 27,
                      height: 30 / 27,
                      letterSpacing: -0.81,
                      fontWeight: FontWeight.w600,
                      color: inkColor,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _clearFinishedJobs(),
                    child: Text(
                      'Clear finished',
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

            // ── Scope Underline Tabs (All / Running / Done / Failed) ─
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kGutter),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: const EdgeInsets.only(right: 20),
                indicatorPadding: const EdgeInsets.only(bottom: 2),
                indicator: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: inkColor, width: 2.0),
                  ),
                ),
                labelColor: inkColor,
                unselectedLabelColor: ink3Color,
                labelStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.11,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.11,
                ),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: ref.tr('tab_all')),
                  const Tab(text: 'Running'),
                  const Tab(text: 'Done'),
                  const Tab(text: 'Failed'),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Jobs Content ──────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadJobs,
                color: inkColor,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildJobList(_filterJobs(jobsState.jobs, null), isDark),
                    _buildJobList(_filterJobs(jobsState.jobs, JobStatus.running), isDark),
                    _buildJobList(_filterJobs(jobsState.jobs, JobStatus.completed), isDark),
                    _buildJobList(_filterJobs(jobsState.jobs, JobStatus.failed), isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobList(List<Job> jobs, bool isDark) {
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    if (jobs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(kGutter),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? Tone.darkSurface : Tone.surface,
                  borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(color: isDark ? Tone.darkLineStrong : Tone.lineStrong, width: 1),
                ),
                child: Icon(Icons.work_outline_rounded, size: 22, color: ink3Color),
              ),
              const SizedBox(height: 12),
              Text(
                'No jobs in this view',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: isDark ? Tone.darkInk : Tone.ink),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 80),
      child: ListGroup(
        children: jobs.map((job) {
          final title = _getJobTitle(job);
          final ext = _getJobExt(job);
          final statusText = _getJobStatusText(job);
          final isRunning = job.status.isInProgress;

          return InkWell(
            onTap: () => context.openJobDetail(job.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 64,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kPad),
                    child: Row(
                      children: [
                        TypeMark(extension: ext, isDense: true),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? Tone.darkInk : Tone.ink,
                                  letterSpacing: -0.11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: _getJobStatusColor(job, isDark),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (job.status.isCompleted)
                          GestureDetector(
                            onTap: () => context.openJobDetail(job.id),
                            child: Text(
                              'Open',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Tone.darkSignal : Tone.signal,
                              ),
                            ),
                          ),
                        if (job.status.isFailed)
                          GestureDetector(
                            onTap: () => _retryJob(job),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Tone.danger,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (isRunning)
                  LinearProgressIndicator(
                    value: job.progress,
                    minHeight: 2,
                    backgroundColor: isDark ? Tone.darkLine : Tone.line,
                    color: isDark ? Tone.darkInk : Tone.ink,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _retryJob(Job job) async {
    try {
      await ref.read(jobsListProvider.notifier).retryJob(job.id);
    } catch (_) {}
  }

  Future<void> _clearFinishedJobs() async {
    try {
      await ref.read(jobsRepositoryProvider).clearAllJobs();
      await ref.read(jobsListProvider.notifier).loadJobs(refresh: true);
    } catch (_) {}
  }

  String _getJobTitle(Job job) {
    switch (job.type.toUpperCase()) {
      case 'IMAGE_TO_PDF': return 'Images to PDF';
      case 'PDF_MERGE': return 'Merge PDFs';
      case 'PDF_SPLIT': return 'Split PDF';
      case 'PDF_REORDER': return 'Reorder pages';
      case 'IMAGE_COMPRESS': return 'Compress Image';
      case 'VIDEO_COMPRESS': return 'Compress Video';
      case 'PDF_COMPRESS': return 'Compress PDF';
      case 'IMAGE_FORMAT': return 'Change format';
      case 'IMAGE_TRANSFORM': return 'Resize, rotate, crop';
      case 'DOCX_TO_PDF': return 'DOCX to PDF';
      case 'OCR': return 'Extract text';
      default: return job.type.replaceAll('_', ' ');
    }
  }

  String _getJobExt(Job job) {
    if (job.outputFiles.isNotEmpty) {
      final name = job.outputFiles.first.originalName;
      if (name.contains('.')) return name.split('.').last;
    }
    if (job.type.contains('PDF')) return 'pdf';
    if (job.type.contains('IMAGE')) return 'img';
    return 'doc';
  }

  String _getJobStatusText(Job job) {
    if (job.status.isInProgress) {
      final prog = ((job.progress ?? 0.0) * 100).toInt();
      return 'Converting $prog%';
    }
    if (job.status.isCompleted) {
      final timeStr = _formatDate(job.completedAt ?? job.createdAt);
      if (job.outputFiles.isNotEmpty) {
        return 'Done $timeStr, ${_formatSize(job.outputFiles.first.size)}';
      }
      return 'Done $timeStr';
    }
    if (job.status.isFailed) {
      return job.error != null ? 'Stopped — ${job.error}' : 'Stopped — error occurred';
    }
    return 'Pending';
  }

  Color _getJobStatusColor(Job job, bool isDark) {
    if (job.status.isCompleted) return isDark ? Tone.darkInk3 : Tone.ink3;
    if (job.status.isFailed) return Tone.danger;
    return isDark ? Tone.darkInk2 : Tone.ink2;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('d MMM').format(date);
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
