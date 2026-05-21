import 'package:flutter/foundation.dart';

class PrivacySafeLogger {
  const PrivacySafeLogger({this.enabledInDebug = true});

  static final RegExp _dateLikeValue = RegExp(r'\b\d{4}-\d{2}-\d{2}\b');

  static const Set<String> _blockedMetadataKeys = <String>{
    'date',
    'dates',
    'periodDate',
    'periodStart',
    'periodStartDate',
    'cycleLength',
    'flow',
    'flowLevel',
    'energy',
    'energyLevel',
    'symptom',
    'symptoms',
    'mood',
    'moodTag',
    'note',
    'notes',
    'reminderLabel',
  };

  final bool enabledInDebug;

  void info(String event, {Map<String, Object?> metadata = const {}}) {
    if (!enabledInDebug) {
      return;
    }

    final safeMetadata = _sanitizedMetadata(metadata);
    assert(() {
      debugPrint('LunaBloom:$event $safeMetadata');
      return true;
    }());
  }

  Map<String, Object?> _sanitizedMetadata(Map<String, Object?> metadata) {
    return Map<String, Object?>.fromEntries(
      metadata.entries
          .where((entry) => !_isBlockedKey(entry.key))
          .map(
            (entry) => MapEntry<String, Object?>(
              entry.key,
              _sanitizedValue(entry.value),
            ),
          ),
    );
  }

  bool _isBlockedKey(String key) {
    final normalizedKey = key.toLowerCase();
    return _blockedMetadataKeys.any(normalizedKey.contains);
  }

  Object? _sanitizedValue(Object? value) {
    if (value is DateTime) {
      return '[redacted-date]';
    }

    if (value is String && _dateLikeValue.hasMatch(value)) {
      return '[redacted-date]';
    }

    if (value is Map) {
      return Map<String, Object?>.fromEntries(
        value.entries
            .map(
              (entry) =>
                  MapEntry<String, Object?>(entry.key.toString(), entry.value),
            )
            .where((entry) => !_isBlockedKey(entry.key))
            .map(
              (entry) => MapEntry<String, Object?>(
                entry.key,
                _sanitizedValue(entry.value),
              ),
            ),
      );
    }

    if (value is Iterable) {
      return '[redacted-list]';
    }

    return value;
  }
}
