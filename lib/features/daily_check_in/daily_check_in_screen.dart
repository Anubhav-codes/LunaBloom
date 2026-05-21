import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/cycle_log_entry.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../shared/widgets/luna_gradient_background.dart';
import '../../shared/widgets/luna_pressable.dart';

class DailyCheckInScreen extends StatefulWidget {
  const DailyCheckInScreen({
    required this.cycleLogRepository,
    DateTime? initialDate,
    super.key,
  }) : _initialDate = initialDate;

  final CycleLogRepository cycleLogRepository;
  final DateTime? _initialDate;

  @override
  State<DailyCheckInScreen> createState() => _DailyCheckInScreenState();
}

class _DailyCheckInScreenState extends State<DailyCheckInScreen> {
  static const List<String> _symptomOptions = <String>[
    'Cramps',
    'Bloating',
    'Headache',
    'Fatigue',
    'Acne',
    'Cravings',
    'Tender breasts',
    'Backache',
  ];

  static const List<String> _moodOptions = <String>[
    'Calm',
    'Tender',
    'Bright',
    'Low',
    'Tense',
  ];

  static const List<_EnergyOption> _energyOptions = <_EnergyOption>[
    _EnergyOption(1, 'Drained'),
    _EnergyOption(2, 'Low'),
    _EnergyOption(3, 'Steady'),
    _EnergyOption(4, 'Lifted'),
    _EnergyOption(5, 'Radiant'),
  ];

  final TextEditingController _noteController = TextEditingController();

  late final DateTime _entryDate;
  CycleLogEntry? _existingEntry;
  FlowLevel? _selectedFlow;
  String? _selectedMood;
  int? _selectedEnergy;
  Set<String> _selectedSymptoms = <String>{};
  bool _isLoading = true;
  bool _isSaving = false;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _entryDate = _dateOnly(widget._initialDate ?? DateTime.now());
    _loadToday();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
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
                              Text(
                                'Daily check-in',
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            _existingEntry == null
                                ? 'How would you like to log today?'
                                : 'Edit today with whatever changed.',
                            style: textTheme.displaySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Everything here is optional and saved locally on this device. LunaBloom looks for patterns over time, not diagnoses.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: lunaTheme.supportText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _CheckInSection(
                            title: 'Flow',
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: FlowLevel.values
                                  .map((flow) {
                                    return _SelectableChip(
                                      label: _flowLabel(flow),
                                      selected: _selectedFlow == flow,
                                      onSelected: () {
                                        setState(() {
                                          _selectedFlow = _selectedFlow == flow
                                              ? null
                                              : flow;
                                        });
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                          _CheckInSection(
                            title: 'Symptoms',
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _symptomOptions
                                  .map((symptom) {
                                    return _SelectableChip(
                                      label: symptom,
                                      selected: _selectedSymptoms.contains(
                                        symptom,
                                      ),
                                      onSelected: () {
                                        setState(() {
                                          final next = Set<String>.from(
                                            _selectedSymptoms,
                                          );
                                          next.contains(symptom)
                                              ? next.remove(symptom)
                                              : next.add(symptom);
                                          _selectedSymptoms = next;
                                        });
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                          _CheckInSection(
                            title: 'Mood',
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _moodOptions
                                  .map((mood) {
                                    return _SelectableChip(
                                      label: mood,
                                      selected: _selectedMood == mood,
                                      onSelected: () {
                                        setState(() {
                                          _selectedMood = _selectedMood == mood
                                              ? null
                                              : mood;
                                        });
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                          _CheckInSection(
                            title: 'Energy',
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _energyOptions
                                  .map((energy) {
                                    return _SelectableChip(
                                      label: energy.label,
                                      selected: _selectedEnergy == energy.value,
                                      onSelected: () {
                                        setState(() {
                                          _selectedEnergy =
                                              _selectedEnergy == energy.value
                                              ? null
                                              : energy.value;
                                        });
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                          _CheckInSection(
                            title: 'Private note',
                            child: TextField(
                              controller: _noteController,
                              minLines: 3,
                              maxLines: 6,
                              textInputAction: TextInputAction.newline,
                              decoration: const InputDecoration(
                                hintText: 'Add anything you want to remember.',
                                alignLabelWithHint: true,
                                labelText: 'Note',
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AnimatedSwitcher(
                            duration: reduceMotion
                                ? AppMotion.instant
                                : AppMotion.standard,
                            child: _showSuccess
                                ? const _SuccessBloom(
                                    key: ValueKey<String>('success'),
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey<String>('empty'),
                                  ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          LunaPressable(
                            semanticLabel: _existingEntry == null
                                ? 'Save check-in'
                                : 'Update check-in',
                            onPressed: _isSaving ? null : _save,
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
                                    if (_isSaving) ...<Widget>[
                                      const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                    ],
                                    Text(
                                      _existingEntry == null
                                          ? 'Save check-in'
                                          : 'Update check-in',
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.plumInk,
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
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadToday() async {
    final existing = await widget.cycleLogRepository.getCycleLogForDate(
      _entryDate,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _existingEntry = existing;
      _selectedFlow = existing?.flowLevel;
      _selectedSymptoms = existing == null
          ? <String>{}
          : existing.symptomTags.toSet();
      _selectedMood = existing?.moodTag;
      _selectedEnergy = existing?.energyLevel;
      _noteController.text = existing?.note ?? '';
      _isLoading = false;
    });
  }

  Future<void> _save() async {
    setState(() {
      _isSaving = true;
      _showSuccess = false;
    });

    final now = DateTime.now();
    final note = _noteController.text.trim();
    final entry = CycleLogEntry(
      id: _existingEntry?.id,
      logDate: _entryDate,
      flowLevel: _selectedFlow,
      symptomTags: _selectedSymptoms.toList(growable: false)..sort(),
      moodTag: _selectedMood,
      energyLevel: _selectedEnergy,
      note: note.isEmpty ? null : note,
      createdAt: _existingEntry?.createdAt ?? now,
      updatedAt: now,
    );

    final saved = await widget.cycleLogRepository.saveCycleLog(entry);

    if (!mounted) {
      return;
    }

    setState(() {
      _existingEntry = saved;
      _isSaving = false;
      _showSuccess = true;
    });
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _flowLabel(FlowLevel flow) {
    return switch (flow) {
      FlowLevel.spotting => 'Spotting',
      FlowLevel.light => 'Light',
      FlowLevel.medium => 'Medium',
      FlowLevel.heavy => 'Heavy',
    };
  }
}

class _CheckInSection extends StatelessWidget {
  const _CheckInSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _SelectableChip extends StatelessWidget {
  const _SelectableChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: true,
      checkmarkColor: AppColors.deepPlum,
      side: BorderSide(
        color: selected ? AppColors.lavenderDeep : AppColors.outline,
      ),
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surface.withValues(alpha: 0.72),
      selectedColor: AppColors.lavenderMist,
      visualDensity: VisualDensity.comfortable,
    );
  }
}

class _SuccessBloom extends StatelessWidget {
  const _SuccessBloom({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0.92, end: 1),
      duration: reduceMotion ? AppMotion.instant : AppMotion.expressive,
      curve: AppMotion.tactileEase,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.sageMist,
          borderRadius: AppRadius.medium,
          border: Border.all(color: AppColors.sageCalm.withValues(alpha: 0.32)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.sageCalm,
                borderRadius: AppRadius.pill,
              ),
              child: const Icon(Icons.check, color: AppColors.moonIvory),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Saved on this device.',
                style: textTheme.titleSmall?.copyWith(color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnergyOption {
  const _EnergyOption(this.value, this.label);

  final int value;
  final String label;
}
