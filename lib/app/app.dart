import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/local/database/app_database.dart';
import '../data/local/notifications/flutter_local_notification_adapter.dart';
import '../data/repositories/local_cycle_log_repository.dart';
import '../data/repositories/local_user_settings_repository.dart';
import '../domain/repositories/cycle_log_repository.dart';
import '../domain/repositories/user_settings_repository.dart';
import '../domain/services/local_notification_adapter.dart';
import '../domain/services/reminder_scheduler.dart';
import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class LunaBloomApp extends StatefulWidget {
  const LunaBloomApp({
    UserSettingsRepository? settingsRepository,
    CycleLogRepository? cycleLogRepository,
    LocalNotificationAdapter? notificationAdapter,
    super.key,
  }) : _settingsRepository = settingsRepository,
       _cycleLogRepository = cycleLogRepository,
       _notificationAdapter = notificationAdapter;

  final UserSettingsRepository? _settingsRepository;
  final CycleLogRepository? _cycleLogRepository;
  final LocalNotificationAdapter? _notificationAdapter;

  @override
  State<LunaBloomApp> createState() => _LunaBloomAppState();
}

class _LunaBloomAppState extends State<LunaBloomApp>
    with WidgetsBindingObserver {
  late final AppDatabase? _ownedDatabase;
  late final UserSettingsRepository _settingsRepository;
  late final CycleLogRepository _cycleLogRepository;
  late final ReminderScheduler _reminderScheduler;
  late final GoRouter _router;
  bool _privacyShieldVisible = false;

  @override
  void initState() {
    super.initState();

    _ownedDatabase =
        widget._settingsRepository == null || widget._cycleLogRepository == null
        ? AppDatabase()
        : null;
    _settingsRepository =
        widget._settingsRepository ??
        LocalUserSettingsRepository(database: _ownedDatabase!);
    _cycleLogRepository =
        widget._cycleLogRepository ??
        LocalCycleLogRepository(database: _ownedDatabase!);
    _reminderScheduler = ReminderScheduler(
      notificationAdapter:
          widget._notificationAdapter ?? FlutterLocalNotificationAdapter(),
    );
    _router = createAppRouter(
      settingsRepository: _settingsRepository,
      cycleLogRepository: _cycleLogRepository,
      reminderScheduler: _reminderScheduler,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _ownedDatabase?.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_privacyShieldVisible) {
        setState(() => _privacyShieldVisible = false);
      }
      return;
    }

    _updatePrivacyShieldForBackground();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LunaBloom',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
      builder: (context, child) {
        return Stack(
          children: <Widget>[
            ?child,
            if (_privacyShieldVisible) const _PrivacyShield(),
          ],
        );
      },
    );
  }

  Future<void> _updatePrivacyShieldForBackground() async {
    final settings = await _settingsRepository.getOrCreateSettings();
    if (!mounted) {
      return;
    }

    setState(() {
      _privacyShieldVisible = settings.discreetModeEnabled;
    });
  }
}

class _PrivacyShield extends StatelessWidget {
  const _PrivacyShield();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.midnight,
        child: Center(
          child: Text(
            'LunaBloom',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.moonIvory,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
