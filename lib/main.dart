import 'package:flutter/material.dart';
import 'package:flutter_smart_application/screens/home.page.dart';
import 'package:flutter_smart_application/screens/ai_chat.page.dart';
import 'package:flutter_smart_application/screens/login.page.dart';
import 'package:flutter_smart_application/screens/register.page.dart';
import 'package:flutter_smart_application/screens/smart_geo_assist_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hzhfcizsxiyhdyowfszn.supabase.co',
    publishableKey: 'sb_publishable_3iJSC7I8Mi3fJs04J8fS6g_ULTJVP_8',

  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Vérification de la session Supabase
      initialRoute: _supabase.auth.currentSession != null ? '/home' : '/login',

      routes: {
        '/login': (context) => LoginPage(),

        '/register': (context) => RegisterPage(),
        '/smart-geo-assist': (context) => SmartGeoAssistPage(),


        '/home': (context) =>
            _supabase.auth.currentSession != null ? HomePage() : LoginPage(),

        '/ai-chat': (context) =>
            _supabase.auth.currentSession != null ? AIChatPage() : LoginPage(),
      },
    );
  }
}
