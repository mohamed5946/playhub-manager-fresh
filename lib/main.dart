import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_theme.dart';
import 'data/database.dart';
import 'data/setup_repository.dart';
import 'features/auth/auth_screen.dart';
import 'features/auth/setup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.open();
  runApp(const ProviderScope(child: PlayHubApp()));
}

class PlayHubApp extends StatelessWidget {
  const PlayHubApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'PlayHub Manager', debugShowCheckedModeBanner: false,
    theme: AppTheme.dark(), locale: const Locale('ar'), supportedLocales: const [Locale('ar'),Locale('en')],
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate,GlobalWidgetsLocalizations.delegate,GlobalCupertinoLocalizations.delegate],
    home: FutureBuilder<bool>(future: SetupRepository().isConfigured(),builder:(context,s){
      if(!s.hasData) return const Scaffold(body:Center(child:CircularProgressIndicator()));
      return s.data! ? const AuthScreen() : const SetupScreen();
    }),
  );
}
