import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/instrument_widgets.dart';

/// Notification history screen
class NotificationHistoryScreen extends ConsumerWidget {
  const NotificationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: GrowwAppBar(
        title: 'Notification History',
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep_rounded, color: ink2Color, size: 20),
            onPressed: () => _showClearDialog(context),
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: _buildBody(context, isDark),
    );
  }

  Widget _buildBody(BuildContext context, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 64,
            color: ink2Color,
          ),
          const SizedBox(height: 16),
          Text(
            'No notification history yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: inkColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Notifications will appear here',
            style: TextStyle(
              fontSize: 13,
              color: ink2Color,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? Tone.darkSurface : Tone.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(kRadius))),
        title: Text('Clear History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? Tone.darkInk : Tone.ink)),
        content: Text('Are you sure you want to clear all notification history?', style: TextStyle(fontSize: 13.5, color: isDark ? Tone.darkInk2 : Tone.ink2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: isDark ? Tone.darkInk2 : Tone.ink2)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification history cleared')),
              );
            },
            child: Text('Clear', style: TextStyle(color: Tone.danger, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
