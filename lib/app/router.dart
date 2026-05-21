import 'package:go_router/go_router.dart';

import '../domain/repositories/cycle_log_repository.dart';
import '../domain/repositories/user_settings_repository.dart';
import '../domain/services/reminder_scheduler.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/daily_check_in/daily_check_in_screen.dart';
import '../features/debug/moon_orb_timeline_preview_screen.dart';
import '../features/garden/bloom_garden_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insights/symptom_constellation_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/reminders/reminder_settings_screen.dart';
import '../features/settings/settings_screens.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String dailyCheckIn = '/daily-check-in';
  static const String calendar = '/calendar';
  static const String bloomGarden = '/bloom-garden';
  static const String symptomConstellation = '/symptom-constellation';
  static const String reminders = '/reminders';
  static const String settings = '/settings';
  static const String moonOrbTimelineDebug = '/debug/moon-orb-timeline';
}

GoRouter createAppRouter({
  required UserSettingsRepository settingsRepository,
  required CycleLogRepository cycleLogRepository,
  required ReminderScheduler reminderScheduler,
  String initialLocation = AppRoutes.home,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) async {
      if (state.matchedLocation == AppRoutes.moonOrbTimelineDebug) {
        return null;
      }

      final settings = await settingsRepository.getOrCreateSettings();
      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;

      if (!settings.onboardingCompleted && !isOnboarding) {
        return AppRoutes.onboarding;
      }

      if (settings.onboardingCompleted && isOnboarding) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => LunaBloomHomeScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.dailyCheckIn,
        builder: (context, state) => DailyCheckInScreen(
          cycleLogRepository: cycleLogRepository,
          initialDate: _parseRouteDate(state.uri.queryParameters['date']),
        ),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) => CalendarScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.bloomGarden,
        builder: (context, state) => BloomGardenScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.symptomConstellation,
        builder: (context, state) => SymptomConstellationScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
        ),
      ),
      GoRoute(
        path: AppRoutes.reminders,
        builder: (context, state) => ReminderSettingsScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
          reminderScheduler: reminderScheduler,
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.moonOrbTimelineDebug,
        builder: (context, state) => const MoonOrbTimelinePreviewScreen(),
      ),
      GoRoute(
        path: '/settings/privacy',
        builder: (context, state) =>
            PrivacySettingsScreen(settingsRepository: settingsRepository),
      ),
      GoRoute(
        path: '/settings/export',
        builder: (context, state) => ExportDataScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
        ),
      ),
      GoRoute(
        path: '/settings/delete',
        builder: (context, state) => DeleteDataScreen(
          settingsRepository: settingsRepository,
          cycleLogRepository: cycleLogRepository,
          reminderScheduler: reminderScheduler,
        ),
      ),
      GoRoute(
        path: '/settings/disclaimer',
        builder: (context, state) => const MedicalDisclaimerScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) =>
            LunaBloomOnboardingScreen(settingsRepository: settingsRepository),
      ),
    ],
  );
}

DateTime? _parseRouteDate(String? value) {
  if (value == null) {
    return null;
  }

  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) {
    return null;
  }

  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }

  return date;
}
