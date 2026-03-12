import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mind_ease_ui/auth/reset_password_screen.dart';
import 'package:mind_ease_ui/splash/splash_Screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zqtnsjpkzmzvqjzuwrvy.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpxdG5zanBrem16dnFqenV3cnZ5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkxNjUyNDUsImV4cCI6MjA4NDc0MTI0NX0.Ue0tUPD_eNIWnwulCLYruE9m3hMIqDzB5g97gqD-NXk',
  );

  // (WEB) parse URL recovery token saat user masuk dari link email
  if (kIsWeb) {
    try {
      await Supabase.instance.client.auth.getSessionFromUrl(Uri.base);
    } catch (_) {
      // aman di-ignore
    }
  }

  bool pushedRecovery = false;

  // Listener auth event: kalau event recovery -> buka ResetPasswordScreen
  Supabase.instance.client.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.passwordRecovery && !pushedRecovery) {
      pushedRecovery = true;

      final ctx = navKey.currentContext;
      if (ctx == null) return;

      Navigator.of(ctx).push(
        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
      );
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navKey,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}