import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../shared/widgets/luna_gradient_background.dart';
import '../../shared/widgets/luna_pressable.dart';
import 'onboarding_validation.dart';

class LunaBloomOnboardingScreen extends StatefulWidget {
  const LunaBloomOnboardingScreen({
    required UserSettingsRepository settingsRepository,
    super.key,
  }) : _settingsRepository = settingsRepository;

  final UserSettingsRepository _settingsRepository;

  @override
  State<LunaBloomOnboardingScreen> createState() =>
      _LunaBloomOnboardingScreenState();
}

class _LunaBloomOnboardingScreenState extends State<LunaBloomOnboardingScreen> {
  static const int _lastStep = 6;

  final TextEditingController _lastPeriodController = TextEditingController();
  final TextEditingController _cycleLengthController = TextEditingController(
    text: '28',
  );
  final TextEditingController _periodLengthController = TextEditingController(
    text: '5',
  );

  int _step = 0;
  bool _remindersEnabled = false;
  bool _discreetModeEnabled = false;
  bool _isSaving = false;
  String? _lastPeriodError;
  String? _cycleLengthError;
  String? _periodLengthError;

  @override
  void dispose() {
    _lastPeriodController.dispose();
    _cycleLengthController.dispose();
    _periodLengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ProgressHeader(step: _step),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedSwitcher(
                      duration: reduceMotion
                          ? AppMotion.instant
                          : AppMotion.expressive,
                      switchInCurve: AppMotion.silkEase,
                      switchOutCurve: AppMotion.calmEase,
                      child: KeyedSubtree(
                        key: ValueKey<int>(_step),
                        child: _buildStep(context),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        if (_step > 0)
                          OutlinedButton.icon(
                            onPressed: _isSaving ? null : _previousStep,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Back'),
                          ),
                        if (_step == 5)
                          TextButton(
                            onPressed: _isSaving
                                ? null
                                : () {
                                    setState(() => _remindersEnabled = false);
                                    _nextStep();
                                  },
                            child: const Text('Skip reminders'),
                          ),
                        if (_step == 6)
                          TextButton(
                            onPressed: _isSaving
                                ? null
                                : () {
                                    setState(
                                      () => _discreetModeEnabled = false,
                                    );
                                    _finish();
                                  },
                            child: const Text('Use standard look'),
                          ),
                        _PrimaryAction(
                          isSaving: _isSaving,
                          label: _step == _lastStep
                              ? 'Finish setup'
                              : _step == 2
                              ? 'I understand'
                              : 'Continue',
                          onPressed: _isSaving
                              ? null
                              : _step == _lastStep
                              ? _finish
                              : _nextStep,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'No account is needed. You can change these choices later.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: context.lunaTheme.supportText,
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

  Widget _buildStep(BuildContext context) {
    return switch (_step) {
      0 => const _IntroStep(
        icon: Icons.spa_outlined,
        eyebrow: 'Welcome to LunaBloom',
        title: 'A calmer place to notice your cycle patterns.',
        body:
            'Track periods, symptoms, moods, reminders, and notes with a gentle experience designed around privacy and personal control.',
      ),
      1 => const _IntroStep(
        icon: Icons.lock_outline,
        eyebrow: 'Privacy first',
        title: 'Your cycle data stays on this device by default.',
        body:
            'LunaBloom does not require an account, cloud sync, ads, or third-party analytics. Exporting or deleting data will always be an explicit choice.',
      ),
      2 => const _IntroStep(
        icon: Icons.health_and_safety_outlined,
        eyebrow: 'Health boundary',
        title: 'Estimates are supportive, not medical advice.',
        body:
            'LunaBloom provides estimates based on the information you enter. It is not medical advice, diagnosis, contraception, or emergency care. For health concerns, speak with a qualified clinician.',
      ),
      3 => _LastPeriodStep(
        controller: _lastPeriodController,
        errorText: _lastPeriodError,
        onPickDate: _pickLastPeriodDate,
      ),
      4 => _CycleLengthStep(
        cycleLengthController: _cycleLengthController,
        periodLengthController: _periodLengthController,
        cycleLengthError: _cycleLengthError,
        periodLengthError: _periodLengthError,
      ),
      5 => _PreferenceStep(
        icon: Icons.notifications_none,
        title: 'Would you like a gentle reminder?',
        body:
            'Reminders are optional. Notification labels stay neutral so intimate details are not shown on the lock screen.',
        value: _remindersEnabled,
        valueLabel: 'Enable private reminders',
        onChanged: (value) => setState(() => _remindersEnabled = value),
      ),
      6 => _PreferenceStep(
        icon: Icons.visibility_off_outlined,
        title: 'Choose discreet mode if you share your space.',
        body:
            'Discreet mode uses a calmer neutral look and private labels. You can turn it on or off later.',
        value: _discreetModeEnabled,
        valueLabel: 'Use discreet mode',
        onChanged: (value) => setState(() => _discreetModeEnabled = value),
      ),
      _ => const SizedBox.shrink(),
    };
  }

  Future<void> _pickLastPeriodDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _parseDate(_lastPeriodController.text) ?? now,
      firstDate: now.subtract(
        const Duration(days: OnboardingValidation.maxLastPeriodAgeDays),
      ),
      lastDate: now,
      helpText: 'Last period start date',
    );

    if (selected == null) {
      return;
    }

    setState(() {
      _lastPeriodController.text = _formatDate(selected);
      _lastPeriodError = null;
    });
  }

  void _previousStep() {
    setState(() {
      _step = (_step - 1).clamp(0, _lastStep);
    });
  }

  void _nextStep() {
    if (!_validateCurrentStep()) {
      return;
    }

    setState(() {
      _step = (_step + 1).clamp(0, _lastStep);
    });
  }

  Future<void> _finish() async {
    if (!_validateAllSetupInputs()) {
      setState(() => _step = _lastPeriodError != null ? 3 : 4);
      return;
    }

    setState(() => _isSaving = true);

    final existingSettings = await widget._settingsRepository
        .getOrCreateSettings();
    final now = DateTime.now();
    final savedSettings = existingSettings.copyWith(
      onboardingCompleted: true,
      lastPeriodStartDate: _parseDate(_lastPeriodController.text),
      usualCycleLengthDays: int.tryParse(_cycleLengthController.text.trim()),
      usualPeriodLengthDays: int.tryParse(_periodLengthController.text.trim()),
      notificationsEnabled: _remindersEnabled,
      discreetModeEnabled: _discreetModeEnabled,
      updatedAt: now,
    );

    await widget._settingsRepository.saveSettings(savedSettings);

    if (!mounted) {
      return;
    }

    context.go(AppRoutes.home);
  }

  bool _validateCurrentStep() {
    if (_step == 3) {
      final error = OnboardingValidation.validateLastPeriodStart(
        _parseDate(_lastPeriodController.text),
        DateTime.now(),
      );
      setState(() => _lastPeriodError = error);
      return error == null;
    }

    if (_step == 4) {
      return _validateCycleLengths();
    }

    return true;
  }

  bool _validateAllSetupInputs() {
    final lastPeriodError = OnboardingValidation.validateLastPeriodStart(
      _parseDate(_lastPeriodController.text),
      DateTime.now(),
    );
    final lengthsAreValid = _validateCycleLengths();

    setState(() => _lastPeriodError = lastPeriodError);
    return lastPeriodError == null && lengthsAreValid;
  }

  bool _validateCycleLengths() {
    final cycleLengthError = OnboardingValidation.validateCycleLength(
      int.tryParse(_cycleLengthController.text.trim()),
    );
    final periodLengthError = OnboardingValidation.validatePeriodLength(
      int.tryParse(_periodLengthController.text.trim()),
    );

    setState(() {
      _cycleLengthError = cycleLengthError;
      _periodLengthError = periodLengthError;
    });

    return cycleLengthError == null && periodLengthError == null;
  }

  DateTime? _parseDate(String value) {
    final trimmed = value.trim();
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
    if (match == null) {
      return null;
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }

    return parsed;
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = (step + 1) / 7;

    return Semantics(
      label: 'Onboarding step ${step + 1} of 7',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('LunaBloom', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: AppRadius.pill,
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 0.64),
              color: AppColors.sageCalm,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroStep extends StatelessWidget {
  const _IntroStep({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _OnboardingGlyph(icon: icon),
        const SizedBox(height: AppSpacing.xl),
        Text(
          eyebrow,
          style: textTheme.titleSmall?.copyWith(color: AppColors.lavenderDeep),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: textTheme.displaySmall),
        const SizedBox(height: AppSpacing.md),
        Text(
          body,
          style: textTheme.bodyLarge?.copyWith(color: lunaTheme.supportText),
        ),
      ],
    );
  }
}

class _LastPeriodStep extends StatelessWidget {
  const _LastPeriodStep({
    required this.controller,
    required this.errorText,
    required this.onPickDate,
  });

  final TextEditingController controller;
  final String? errorText;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _OnboardingGlyph(icon: Icons.calendar_month_outlined),
        const SizedBox(height: AppSpacing.xl),
        Text('Last period start', style: textTheme.displaySmall),
        const SizedBox(height: AppSpacing.md),
        Text(
          'This anchors your predicted period window. Use the first day bleeding began, based only on what you remember.',
          style: textTheme.bodyLarge?.copyWith(
            color: context.lunaTheme.supportText,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: controller,
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Date',
            hintText: 'YYYY-MM-DD',
            errorText: errorText,
            suffixIcon: IconButton(
              tooltip: 'Choose date',
              onPressed: onPickDate,
              icon: const Icon(Icons.event_outlined),
            ),
          ),
        ),
      ],
    );
  }
}

class _CycleLengthStep extends StatelessWidget {
  const _CycleLengthStep({
    required this.cycleLengthController,
    required this.periodLengthController,
    required this.cycleLengthError,
    required this.periodLengthError,
  });

  final TextEditingController cycleLengthController;
  final TextEditingController periodLengthController;
  final String? cycleLengthError;
  final String? periodLengthError;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _OnboardingGlyph(icon: Icons.water_drop_outlined),
        const SizedBox(height: AppSpacing.xl),
        Text('Usual timing', style: textTheme.displaySmall),
        const SizedBox(height: AppSpacing.md),
        Text(
          'A simple starting estimate works best with a usual cycle length and period length. You can adjust both later.',
          style: textTheme.bodyLarge?.copyWith(
            color: context.lunaTheme.supportText,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: cycleLengthController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Usual cycle length',
            suffixText: 'days',
            errorText: cycleLengthError,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: periodLengthController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Usual period length',
            suffixText: 'days',
            errorText: periodLengthError,
          ),
        ),
      ],
    );
  }
}

class _PreferenceStep extends StatelessWidget {
  const _PreferenceStep({
    required this.icon,
    required this.title,
    required this.body,
    required this.value,
    required this.valueLabel,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool value;
  final String valueLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _OnboardingGlyph(icon: icon),
        const SizedBox(height: AppSpacing.xl),
        Text(title, style: textTheme.displaySmall),
        const SizedBox(height: AppSpacing.md),
        Text(
          body,
          style: textTheme.bodyLarge?.copyWith(
            color: context.lunaTheme.supportText,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(valueLabel, style: textTheme.titleMedium),
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _OnboardingGlyph extends StatelessWidget {
  const _OnboardingGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final lunaTheme = context.lunaTheme;

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        gradient: lunaTheme.auraGradient,
        borderRadius: AppRadius.large,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: lunaTheme.softShadow,
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(icon, color: AppColors.deepPlum, size: 32),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    required this.isSaving,
    required this.label,
    required this.onPressed,
  });

  final bool isSaving;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return LunaPressable(
      semanticLabel: label,
      onPressed: onPressed,
      borderRadius: AppRadius.small,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: lunaTheme.auraGradient,
          borderRadius: AppRadius.small,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: lunaTheme.softShadow,
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: AppSpacing.button,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isSaving) ...<Widget>[
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(color: AppColors.plumInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
