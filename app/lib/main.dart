import 'package:flutter/material.dart';

import 'controllers/bill_store.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/paywall_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = BillStore();
  await store.initialize();
  runApp(BillReminderApp(store: store));
}

class BillReminderApp extends StatelessWidget {
  const BillReminderApp({super.key, required this.store});

  final BillStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final settings = store.settings;

        Widget home;
        if (!store.isLoaded) {
          home = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (!settings.onboardingDone) {
          home = OnboardingScreen(store: store);
        } else if (!settings.hasLifetimeAccess) {
          home = PaywallScreen(store: store);
        } else {
          home = MainShell(store: store);
        }

        return MaterialApp(
          title: 'Bill Reminder',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: home,
        );
      },
    );
  }
}
