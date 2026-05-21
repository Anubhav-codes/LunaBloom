import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/prediction/cycle_prediction_service.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../domain/services/reminder_scheduler.dart';
import '../../shared/widgets/luna_gradient_background.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({
    required UserSettingsRepository settingsRepository,
    required CycleLogRepository cycleLogRepository,
    required ReminderScheduler reminderScheduler,
    CyclePredictionService predictionService = const CyclePredictionService(),
    super.key,
  }) : _settingsRepository = settingsRepository,
       _cycleLogRepository = cycleLogRepository,
       _reminderScheduler = reminderScheduler,
       _predictionService = predictionService;

  final UserSettingsRepository _settingsRepository;
  final CycleLogRepository _cycleLogRepository;
  final ReminderScheduler _reminderScheduler;
  final CyclePredictionService _predictionService;

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  final TextEditingController _labelController = TextEditingController();

  UserSettings? _settings;
  bool _isSaving = false;
  String? _permissionMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: settings == null
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: SingleChildScrollView(
                    padding: AppSpacing.screen,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              IconButton(
                                tooltip: 'Back',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text('Reminders', style: textTheme.headlineSmall),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Reminders are scheduled locally on this device. LunaBloom uses neutral labels by default so lock-screen text stays discreet.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: lunaTheme.supportText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (_permissionMessage != null) ...<Widget>[
                            _StatusStrip(message: _permissionMessage!),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          _SettingsPanel(
                            child: SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Enable local reminders'),
                              subtitle: const Text(
                                'LunaBloom will ask your device for notification permission.',
                              ),
                              value: settings.notificationsEnabled,
                              onChanged: _isSaving
                                  ? null
                                  : (value) => _updateSettings(
                                      settings.copyWith(
                                        notificationsEnabled: value,
                                        periodReminderEnabled: value
                                            ? settings.periodReminderEnabled
                                            : false,
                                        checkInReminderEnabled: value
                                            ? settings.checkInReminderEnabled
                                            : false,
                                      ),
                                      requestPermission: value,
                                    ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SettingsPanel(
                            child: Column(
                              children: <Widget>[
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Period estimate reminder'),
                                  subtitle: const Text(
                                    'Uses predicted period windows as estimates, not medical advice.',
                                  ),
                                  value:
                                      settings.notificationsEnabled &&
                                      settings.periodReminderEnabled,
                                  onChanged:
                                      !settings.notificationsEnabled ||
                                          _isSaving
                                      ? null
                                      : (value) => _updateSettings(
                                          settings.copyWith(
                                            periodReminderEnabled: value,
                                          ),
                                        ),
                                ),
                                const Divider(),
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Daily check-in reminder'),
                                  subtitle: const Text(
                                    'A neutral prompt to log only what you want.',
                                  ),
                                  value:
                                      settings.notificationsEnabled &&
                                      settings.checkInReminderEnabled,
                                  onChanged:
                                      !settings.notificationsEnabled ||
                                          _isSaving
                                      ? null
                                      : (value) => _updateSettings(
                                          settings.copyWith(
                                            checkInReminderEnabled: value,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SettingsPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Reminder time',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                OutlinedButton.icon(
                                  onPressed: _isSaving
                                      ? null
                                      : () => _pickReminderTime(settings),
                                  icon: const Icon(Icons.schedule),
                                  label: Text(_formatTime(settings)),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Period reminder lead time',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                SegmentedButton<int>(
                                  segments: const <ButtonSegment<int>>[
                                    ButtonSegment<int>(
                                      value: 1,
                                      label: Text('1 day'),
                                    ),
                                    ButtonSegment<int>(
                                      value: 2,
                                      label: Text('2 days'),
                                    ),
                                    ButtonSegment<int>(
                                      value: 3,
                                      label: Text('3 days'),
                                    ),
                                  ],
                                  selected: <int>{
                                    settings.periodReminderLeadDays.clamp(1, 3),
                                  },
                                  onSelectionChanged: _isSaving
                                      ? null
                                      : (selection) => _updateSettings(
                                          settings.copyWith(
                                            periodReminderLeadDays:
                                                selection.first,
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SettingsPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Discreet notification label',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(
                                  controller: _labelController,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    labelText: 'Notification title',
                                    helperText:
                                        'Keep this neutral for shared spaces.',
                                  ),
                                  onSubmitted: (_) => _saveLabel(settings),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: FilledButton.icon(
                                    onPressed: _isSaving
                                        ? null
                                        : () => _saveLabel(settings),
                                    icon: const Icon(Icons.lock_outline),
                                    label: const Text('Save label'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _loadSettings() async {
    final settings = await widget._settingsRepository.getOrCreateSettings();
    if (!mounted) {
      return;
    }

    setState(() {
      _settings = settings;
      _labelController.text = settings.discreetNotificationLabel;
    });
  }

  Future<void> _pickReminderTime(UserSettings settings) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
      helpText: 'Choose reminder time',
    );
    if (picked == null) {
      return;
    }

    await _updateSettings(
      settings.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _saveLabel(UserSettings settings) async {
    final label = _labelController.text.trim();
    await _updateSettings(
      settings.copyWith(
        discreetNotificationLabel: label.isEmpty ? 'Private reminder' : label,
      ),
    );
  }

  Future<void> _updateSettings(
    UserSettings nextSettings, {
    bool requestPermission = false,
  }) async {
    setState(() {
      _isSaving = true;
      _permissionMessage = null;
    });

    var settingsToSave = nextSettings.copyWith(updatedAt: DateTime.now());
    if (requestPermission) {
      final granted = await widget._reminderScheduler.requestPermission();
      if (!granted) {
        settingsToSave = settingsToSave.copyWith(
          notificationsEnabled: false,
          periodReminderEnabled: false,
          checkInReminderEnabled: false,
        );
        _permissionMessage =
            'Notification permission was not granted. Reminders remain off.';
      } else {
        _permissionMessage =
            'Permission granted. Reminders stay local to this device.';
      }
    }

    final saved = await widget._settingsRepository.saveSettings(settingsToSave);
    await _syncReminders(saved);

    if (!mounted) {
      return;
    }

    setState(() {
      _settings = saved;
      _labelController.text = saved.discreetNotificationLabel;
      _isSaving = false;
    });
  }

  Future<void> _syncReminders(UserSettings settings) async {
    final logs = await widget._cycleLogRepository.getCycleLogs();
    final now = DateTime.now();
    final prediction = widget._predictionService.predict(
      settings: settings,
      logs: logs,
      today: now,
    );
    await widget._reminderScheduler.sync(
      settings: settings,
      prediction: prediction,
      now: now,
    );
  }

  String _formatTime(UserSettings settings) {
    final hour = settings.reminderHour;
    final minute = settings.reminderMinute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:$minute $period';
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

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sageMist,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.sageCalm.withValues(alpha: 0.32)),
      ),
      child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
