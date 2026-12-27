import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/notification_settings.dart';
import '../../widgets/instrument_widgets.dart';

/// Notification preferences screen
class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen> {
  late NotificationSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = const NotificationSettings();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      appBar: const GrowwAppBar(
        title: 'Notification Preferences',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            'Notification Types',
            [
              _buildSwitch(
                'Job Completion',
                'Notify when jobs complete successfully',
                _settings.jobCompletionEnabled,
                (value) => _updateSettings(_settings.copyWith(jobCompletionEnabled: value)),
                isDark,
              ),
              _buildSwitch(
                'Job Failure',
                'Notify when jobs fail',
                _settings.jobFailureEnabled,
                (value) => _updateSettings(_settings.copyWith(jobFailureEnabled: value)),
                isDark,
              ),
              _buildSwitch(
                'Progress Updates',
                'Show progress for long-running jobs',
                _settings.progressEnabled,
                (value) => _updateSettings(_settings.copyWith(progressEnabled: value)),
                isDark,
              ),
            ],
            isDark,
          ),
          const SizedBox(height: 16),
          _buildSection(
            'Notification Behavior',
            [
              _buildSwitch(
                'Sound',
                'Play sound for notifications',
                _settings.soundEnabled,
                (value) => _updateSettings(_settings.copyWith(soundEnabled: value)),
                isDark,
              ),
              _buildSwitch(
                'Vibration',
                'Vibrate for notifications',
                _settings.vibrationEnabled,
                (value) => _updateSettings(_settings.copyWith(vibrationEnabled: value)),
                isDark,
              ),
              _buildSwitch(
                'Show in Foreground',
                'Show notifications when app is open',
                _settings.showInForeground,
                (value) => _updateSettings(_settings.copyWith(showInForeground: value)),
                isDark,
              ),
            ],
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children, bool isDark) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: inkColor,
            ),
          ),
        ),
        ListGroup(
          children: children,
        ),
      ],
    );
  }

  Widget _buildSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    bool isDark,
  ) {
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: inkColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: ink2Color,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: Tone.signal,
    );
  }

  void _updateSettings(NotificationSettings newSettings) {
    setState(() {
      _settings = newSettings;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preferences updated'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}
