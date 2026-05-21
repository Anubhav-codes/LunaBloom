import '../entities/user_settings.dart';

abstract interface class UserSettingsRepository {
  Future<UserSettings> getOrCreateSettings();

  Future<UserSettings> saveSettings(UserSettings settings);

  Future<int> deleteSettings();
}
