import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/instrument_widgets.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSearching = false;
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasLoadedOnce) {
        _loadNotes();
        _hasLoadedOnce = true;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadNotes() {
    ref.read(notesListProvider.notifier).loadNotes(refresh: true);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(notesListProvider.notifier).loadMore();
    }
  }

  void _onSearch(String query) {
    ref.read(notesListProvider.notifier).search(query);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final notesState = ref.watch(notesListProvider);
    ref.watch(colorPaletteProvider);

    final inkColor  = isDark ? Tone.darkInk : Tone.ink;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── App Bar Header ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 8),
                  child: Row(
                    children: [
                      Text(
                        ref.tr('notes_title'),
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
                        onTap: () {
                          setState(() {
                            _isSearching = !_isSearching;
                            if (!_isSearching) {
                              _searchController.clear();
                              _onSearch('');
                            }
                          });
                        },
                        child: Icon(
                          _isSearching ? Icons.close_rounded : Icons.search_rounded,
                          size: 20,
                          color: isDark ? Tone.darkInk2 : Tone.ink2,
                        ),
                      ),
                    ],
                  ),
                ),

                if (_isSearching)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kGutter, vertical: 6),
                    child: InstrumentSearchBar(
                      controller: _searchController,
                      hintText: ref.tr('search_notes_hint'),
                      onChanged: _onSearch,
                    ),
                  ),

                const SizedBox(height: 8),

                // ── Notes List ─────────────────────────────────────────
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => _loadNotes(),
                    color: inkColor,
                    child: _buildNotesBody(notesState, isDark),
                  ),
                ),
              ],
            ),

            // ── Floating Action Button (44px ink button) ─────────────
            Positioned(
              right: kGutter,
              bottom: 20,
              child: GestureDetector(
                onTap: () => context.openNoteEditor(),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isDark ? Tone.darkInk : Tone.ink,
                    borderRadius: BorderRadius.circular(kRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 18, color: isDark ? Tone.darkCanvas : Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        ref.tr('new_note_btn'),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Tone.darkCanvas : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesBody(NotesListState state, bool isDark) {
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    if (state.isLoading && state.notes.isEmpty) {
      return Center(child: CircularProgressIndicator(color: isDark ? Tone.darkInk : Tone.ink, strokeWidth: 2));
    }

    if (state.notes.isEmpty) {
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
                child: Icon(Icons.note_outlined, size: 22, color: ink3Color),
              ),
              const SizedBox(height: 12),
              Text(
                ref.tr('notes_empty_title'),
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: isDark ? Tone.darkInk : Tone.ink),
              ),
              const SizedBox(height: 4),
              Text(
                ref.tr('notes_empty_sub'),
                style: TextStyle(fontSize: 11.5, color: ink3Color),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final pinnedNotes = state.notes.where((n) => n.pinned).toList();
    final unpinnedNotes = state.notes.where((n) => !n.pinned).toList();

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pinnedNotes.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Text(
                ref.tr('pinned'),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ink3Color),
              ),
            ),
            Column(
              children: [
                for (int i = 0; i < pinnedNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _buildNoteRow(pinnedNotes[i], isDark),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (unpinnedNotes.isNotEmpty) ...[
            if (pinnedNotes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  ref.tr('all_notes'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ink3Color),
                ),
              ),
            Column(
              children: [
                for (int i = 0; i < unpinnedNotes.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _buildNoteRow(unpinnedNotes[i], isDark),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }


  Color _tagColor(List<String> tags, bool isDark) {
    if (tags.any((t) => t.toLowerCase().contains('work'))) {
      return isDark ? Tone.darkSignal : Tone.signal; // blue
    }
    if (tags.any((t) => t.toLowerCase().contains('personal'))) {
      return isDark ? Tone.darkTypeXls : Tone.typeXls; // green
    }
    if (tags.any((t) => t.toLowerCase().contains('idea'))) {
      return isDark ? Tone.darkTypePpt : Tone.typePpt; // amber
    }
    return isDark ? Tone.darkLine : Tone.lineStrong; // default grey
  }

  Widget _buildNoteRow(Note note, bool isDark) {
    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    final snippet = note.content.trim().replaceAll('\n', ' ');

    return InkWell(
      borderRadius: BorderRadius.circular(kRadius),
      onTap: () => context.openNoteEditor(noteId: note.id),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Tone.darkSurface : Tone.surface,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border(
            left: BorderSide(color: _tagColor(note.tags, isDark), width: 3),
            top: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
            right: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
            bottom: BorderSide(color: isDark ? Tone.darkLine : Tone.line),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: kPad, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (note.pinned) ...[
                  Icon(Icons.push_pin_rounded, size: 13, color: isDark ? Tone.darkSignal : Tone.signal),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    note.title.isNotEmpty ? note.title : ref.tr('untitled_note'),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: inkColor,
                      letterSpacing: -0.11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (snippet.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                snippet,
                style: TextStyle(
                  fontSize: 11.5,
                  color: ink2Color,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 6),
            Row(
              children: [
                if (note.tags.isNotEmpty)
                  Container(
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: isDark ? Tone.darkLine : Tone.line,
                      borderRadius: BorderRadius.circular(3.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      note.tags.first,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: ink3Color,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  _formatDate(note.updatedAt),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: ink3Color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
