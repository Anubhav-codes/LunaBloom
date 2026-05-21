enum FlowLevel { spotting, light, medium, heavy }

class CycleLogEntry {
  const CycleLogEntry({
    this.id,
    required this.logDate,
    this.flowLevel,
    this.symptomTags = const <String>[],
    this.moodTag,
    this.energyLevel,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final DateTime logDate;
  final FlowLevel? flowLevel;
  final List<String> symptomTags;
  final String? moodTag;
  final int? energyLevel;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  CycleLogEntry copyWith({
    int? id,
    DateTime? logDate,
    FlowLevel? flowLevel,
    List<String>? symptomTags,
    String? moodTag,
    int? energyLevel,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CycleLogEntry(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      flowLevel: flowLevel ?? this.flowLevel,
      symptomTags: symptomTags ?? this.symptomTags,
      moodTag: moodTag ?? this.moodTag,
      energyLevel: energyLevel ?? this.energyLevel,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
