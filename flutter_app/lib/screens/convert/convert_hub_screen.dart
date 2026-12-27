import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/instrument_widgets.dart';

class ConvertHubScreen extends ConsumerStatefulWidget {
  const ConvertHubScreen({super.key});

  @override
  ConsumerState<ConvertHubScreen> createState() => _ConvertHubScreenState();
}

class _ConvertHubScreenState extends ConsumerState<ConvertHubScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    ref.watch(colorPaletteProvider);

    final inkColor  = isDark ? Tone.darkInk : Tone.ink;
    final ink3Color = isDark ? Tone.darkInk3 : Tone.ink3;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ref.tr('tools'),
                      style: TextStyle(
                        fontSize: 27,
                        height: 30 / 27,
                        letterSpacing: -0.81,
                        fontWeight: FontWeight.w600,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InstrumentSearchBar(
                      controller: _searchController,
                      hintText: ref.tr('search_tools_hint'),
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val.toLowerCase();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Categories & Tools List Groups
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 80),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  _buildToolCategories(context, isDark, inkColor, ink3Color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildToolCategories(
    BuildContext context,
    bool isDark,
    Color inkColor,
    Color ink3Color,
  ) {
    final categories = [
      _ToolGroupData(
        title: ref.tr('tab_media'),
        ext: 'img',
        tools: [
          _ToolItemData(ref.tr('tool_img_pdf'), ref.tr('tool_img_pdf_sub'), 'pdf', Icons.picture_as_pdf_rounded, () => context.openImageToPdf()),
          _ToolItemData('Change format', 'PNG, JPG, WebP, GIF, TIFF', 'img', Icons.image_rounded, () => context.openImageFormat()),
          _ToolItemData('Resize, rotate, crop', 'One image at a time', 'img', Icons.crop_rotate_rounded, () => context.openImageTransform()),
          _ToolItemData(ref.tr('tool_ocr'), ref.tr('tool_ocr_sub'), 'doc', Icons.document_scanner_rounded, () => context.openImageOcr()),
          _ToolItemData('Merge Images', 'Combine multiple images into one', 'img', Icons.photo_library_rounded, () => context.openMergeImages()),
          _ToolItemData('Images to PPTX', 'Create presentation from images', 'ppt', Icons.slideshow_rounded, () => context.openImageToPptx()),
        ],
      ),
      _ToolGroupData(
        title: 'PDF',
        ext: 'pdf',
        tools: [
          _ToolItemData(ref.tr('tool_merge'), ref.tr('tool_merge_sub'), 'pdf', Icons.merge_type_rounded, () => context.openPdfMerge()),
          _ToolItemData(ref.tr('tool_split'), ref.tr('tool_split_sub'), 'pdf', Icons.call_split_rounded, () => context.openPdfSplit()),
          _ToolItemData(ref.tr('tool_reorder'), ref.tr('tool_reorder_sub'), 'pdf', Icons.swap_vert_rounded, () => context.openPdfReorder()),
          _ToolItemData('PDF Editor & Sign', 'Draw, highlight, sign & annotate PDFs', 'pdf', Icons.draw_rounded, () => context.openPdfAnnotate()),
          _ToolItemData('PDF Password', 'Protect or unlock PDFs with password', 'pdf', Icons.lock_rounded, () => context.openPdfPassword()),
        ],
      ),
      _ToolGroupData(
        title: ref.tr('tab_documents'),
        ext: 'doc',
        tools: [
          _ToolItemData(ref.tr('tool_docx_pdf'), ref.tr('tool_docx_pdf_sub'), 'pdf', Icons.description_rounded, () => context.openDocumentConvert(type: 'DOCX_TO_PDF', title: 'DOCX to PDF')),
          _ToolItemData('PPTX to PDF', 'Convert presentations to PDF', 'pdf', Icons.slideshow_rounded, () => context.openDocumentConvert(type: 'PPTX_TO_PDF', title: 'PPTX to PDF')),
          _ToolItemData(ref.tr('tool_pdf_pptx'), ref.tr('tool_pdf_pptx_sub'), 'ppt', Icons.picture_as_pdf_rounded, () => context.openDocumentConvert(type: 'PDF_TO_PPTX', title: 'PDF to PPTX')),
        ],
      ),
      _ToolGroupData(
        title: ref.tr('tool_compress'),
        ext: 'pdf',
        tools: [
          _ToolItemData(ref.tr('tool_compress_img'), ref.tr('tool_compress_img_sub'), 'img', Icons.compress_rounded, () => context.openCompressImage()),
          _ToolItemData(ref.tr('tool_compress_video'), ref.tr('tool_compress_video_sub'), 'img', Icons.video_file_rounded, () => context.openCompressVideo()),
          _ToolItemData(ref.tr('tool_compress'), ref.tr('tool_compress_sub'), 'pdf', Icons.compress_rounded, () => context.openCompressPdf()),
        ],
      ),
    ];

    final widgets = <Widget>[];

    for (final group in categories) {
      final filteredTools = _searchQuery.isEmpty
          ? group.tools
          : group.tools.where((t) =>
              t.title.toLowerCase().contains(_searchQuery) ||
              t.description.toLowerCase().contains(_searchQuery)).toList();

      if (filteredTools.isEmpty) continue;

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Row(
            children: [
              Text(
                group.title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: inkColor,
                  letterSpacing: -0.17,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${filteredTools.length}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                  color: ink3Color,
                ),
              ),
            ],
          ),
        ),
      );

      widgets.add(
        ListGroup(
          children: filteredTools.map((tool) {
            return GestureDetector(
              onTap: tool.onTap,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: kPad),
                child: Row(
                  children: [
                    TypeMark(extension: tool.ext, isDense: true, icon: tool.icon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tool.title,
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
                            tool.description,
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
          }).toList(),
        ),
      );
    }

    if (widgets.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No tools found for "$_searchQuery"',
              style: TextStyle(fontSize: 13.5, color: ink3Color),
            ),
          ),
        )
      ];
    }

    return widgets;
  }
}

class _ToolGroupData {
  final String title;
  final String ext;
  final List<_ToolItemData> tools;
  const _ToolGroupData({required this.title, required this.ext, required this.tools});
}

class _ToolItemData {
  final String title;
  final String description;
  final String ext;
  final IconData icon;
  final VoidCallback onTap;
  const _ToolItemData(this.title, this.description, this.ext, this.icon, this.onTap);
}
