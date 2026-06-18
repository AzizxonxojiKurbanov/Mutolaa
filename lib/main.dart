import 'package:flutter/material.dart';
import 'package:mutolaa/presenter/auth/LoginScreen.dart';
import 'package:mutolaa/presenter/navigation/MainNavigationScreen.dart';
import 'package:mutolaa/services/audio_book_handler.dart';
import 'package:mutolaa/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAudioService();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mutolaa',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:
          SupabaseConfig.isConfigured &&
              Supabase.instance.client.auth.currentSession != null
          ? const MainNavigationScreen()
          : const LoginScreen(),
    );
  }
}
