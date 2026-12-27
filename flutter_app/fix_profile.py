import re

with open("lib/screens/settings/profile_screen.dart", "r") as f:
    content = f.read()

import_str = "import '../../widgets/instrument_widgets.dart';\nimport 'package:flutter_animate/flutter_animate.dart';"
content = content.replace("import '../../widgets/instrument_widgets.dart';", import_str)

stats_code = """              const SizedBox(height: 24),
              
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
"""

content = content.replace("              const SizedBox(height: 24),\n\n              // ── Name Input Form", stats_code + "              // ── Name Input Form")

stat_item_code = """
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
"""

content += stat_item_code

with open("lib/screens/settings/profile_screen.dart", "w") as f:
    f.write(content)
