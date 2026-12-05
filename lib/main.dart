import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/services/notification_service.dart';
import 'features/Authentication/Presentation/Pages/login.dart';
import 'features/Authentication/Presentation/Pages/new_password.dart';
import 'features/Home/Presentation/Pages/home_view.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  await NotificationService.instance.init();

  // the user opened the reset-password link from the email
  Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.passwordRecovery) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => const NewPassword()),
      );
    }
  });

  runApp(FamilyAss());
}

class FamilyAss extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final loggedIn = Supabase.instance.client.auth.currentSession != null;

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      home: loggedIn
          ? const HomeView(recentTransactions: [])
          : const Login(),
    );
  }
}