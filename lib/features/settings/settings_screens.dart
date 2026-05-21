import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../domain/services/data_export_service.dart';
import '../../domain/services/reminder_scheduler.dart';
import '../../shared/widgets/luna_gradient_background.dart';

class SettingsHomeScreen extends StatelessWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return _SettingsScaffold(
      title: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Control privacy, exports, reminders, and deletion from this device.',
            style: textTheme.bodyLarge?.copyWith(
              color: context.lunaTheme.supportText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            detail: 'Discreet mode and motion preferences.',
            onTap: () => context.push('/settings/privacy'),
          ),
          _SettingsTile(
            icon: Icons.notifications_none,
            title: 'Reminders',
            detail: 'Local reminder settings with neutral labels.',
            onTap: () => context.push('/reminders'),
          ),
          _SettingsTile(
            icon: Icons.file_download_outlined,
            title: 'Export data',
            detail: 'Generate JSON or CSV only when you ask.',
            onTap: () => context.push('/settings/export'),
          ),
          _SettingsTile(
            icon: Icons.health_and_safety_outlined,
            title: 'Medical disclaimer',
            detail: 'How LunaBloom describes estimates and boundaries.',
            onTap: () => context.push('/settings/disclaimer'),
          ),
          _SettingsTile(
            icon: Icons.delete_outline,
            title: 'Delete all data',
            detail: 'Explicitly remove local logs and settings.',
            destructive: true,
            onTap: () => context.push('/settings/delete'),
          ),
        ],
      ),
    );
  }
}

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({required this.settingsRepository, super.key});

  final UserSettingsRepository settingsRepository;

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  UserSettings? _settings;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return _SettingsScaffold(
      title: 'Privacy',
      child: settings == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _SettingsPanel(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Discreet mode'),
                    subtitle: const Text(
                      'Softens sensitive details and protects the app switcher view.',
                    ),
                    value: settings.discreetModeEnabled,
                    onChanged: _isSaving
                        ? null
                        : (value) => _save(
                            settings.copyWith(discreetModeEnabled: value),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _SettingsPanel(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reduce motion'),
                    subtitle: const Text(
                      'Keeps motion calmer for animated surfaces.',
                    ),
                    value: settings.reducedMotionEnabled,
                    onChanged: _isSaving
                        ? null
                        : (value) => _save(
                            settings.copyWith(reducedMotionEnabled: value),
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _load() async {
    final settings = await widget.settingsRepository.getOrCreateSettings();
    if (!mounted) {
      return;
    }
    setState(() => _settings = settings);
  }

  Future<void> _save(UserSettings settings) async {
    setState(() => _isSaving = true);
    final saved = await widget.settingsRepository.saveSettings(
      settings.copyWith(updatedAt: DateTime.now()),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _settings = saved;
      _isSaving = false;
    });
  }
}

class ExportDataScreen extends StatefulWidget {
  const ExportDataScreen({
    required this.settingsRepository,
    required this.cycleLogRepository,
    DataExportService exportService = const DataExportService(),
    super.key,
  }) : _exportService = exportService;

  final UserSettingsRepository settingsRepository;
  final CycleLogRepository cycleLogRepository;
  final DataExportService _exportService;

  @override
  State<ExportDataScreen> createState() => _ExportDataScreenState();
}

class _ExportDataScreenState extends State<ExportDataScreen> {
  String? _exportText;
  String _format = 'JSON';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return _SettingsScaffold(
      title: 'Export data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Exports are generated only when you tap a button. They include cycle setup, preferences, and check-in data, but not internal database IDs or storage timestamps.',
            style: textTheme.bodyLarge?.copyWith(
              color: context.lunaTheme.supportText,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SegmentedButton<String>(
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(value: 'JSON', label: Text('JSON')),
              ButtonSegment<String>(value: 'CSV', label: Text('CSV')),
            ],
            selected: <String>{_format},
            onSelectionChanged: (selection) {
              setState(() {
                _format = selection.first;
                _exportText = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _generateExport,
            icon: const Icon(Icons.file_download_outlined),
            label: Text('Generate $_format export'),
          ),
          if (_exportText != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(child: Text('Preview', style: textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: _exportText!));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Export copied.')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _ExportPreview(text: _exportText!),
          ],
        ],
      ),
    );
  }

  Future<void> _generateExport() async {
    final settings = await widget.settingsRepository.getOrCreateSettings();
    final logs = await widget.cycleLogRepository.getCycleLogs();
    final export = _format == 'JSON'
        ? widget._exportService.buildJson(settings: settings, logs: logs)
        : widget._exportService.buildCsv(logs: logs);

    if (!mounted) {
      return;
    }
    setState(() => _exportText = export);
  }
}

class DeleteDataScreen extends StatefulWidget {
  const DeleteDataScreen({
    required this.settingsRepository,
    required this.cycleLogRepository,
    required this.reminderScheduler,
    super.key,
  });

  final UserSettingsRepository settingsRepository;
  final CycleLogRepository cycleLogRepository;
  final ReminderScheduler reminderScheduler;

  @override
  State<DeleteDataScreen> createState() => _DeleteDataScreenState();
}

class _DeleteDataScreenState extends State<DeleteDataScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isDeleting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsScaffold(
      title: 'Delete all data',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _WarningPanel(
            message:
                'This removes local cycle logs, notes, symptoms, moods, reminder settings, and onboarding choices from this device. This cannot be undone.',
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Type DELETE to confirm',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.roseShadow,
              foregroundColor: AppColors.moonIvory,
            ),
            onPressed: _controller.text == 'DELETE' && !_isDeleting
                ? _deleteAll
                : null,
            icon: const Icon(Icons.delete_forever),
            label: Text(_isDeleting ? 'Deleting...' : 'Delete all data'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAll() async {
    setState(() => _isDeleting = true);
    await widget.reminderScheduler.cancelAll();
    await widget.cycleLogRepository.deleteAllCycleLogs();
    await widget.settingsRepository.deleteSettings();
    if (!mounted) {
      return;
    }
    context.go('/onboarding');
  }
}

class MedicalDisclaimerScreen extends StatelessWidget {
  const MedicalDisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SettingsScaffold(
      title: 'Medical disclaimer',
      child: _SettingsPanel(
        child: Text(
          'LunaBloom provides estimates based on the information you enter. It is not medical advice, diagnosis, contraception, or emergency care. For health concerns, speak with a qualified clinician.',
        ),
      ),
    );
  }
}

class _SettingsScaffold extends StatelessWidget {
  const _SettingsScaffold({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/'),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.roseShadow : AppColors.sageCalm;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: _SettingsPanel(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: color),
          title: Text(title),
          subtitle: Text(detail),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.78),
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.outline),
      ),
      child: child,
    );
  }
}

class _WarningPanel extends StatelessWidget {
  const _WarningPanel({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.coralSoft,
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.roseShadow.withValues(alpha: 0.3)),
      ),
      child: Text(message, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

class _ExportPreview extends StatelessWidget {
  const _ExportPreview({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 360),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.moonIvory.withValues(alpha: 0.78),
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.outline),
      ),
      child: SingleChildScrollView(
        child: SelectionArea(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ),
    );
  }
}
