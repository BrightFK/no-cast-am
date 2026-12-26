import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import '../features/home/presentation/home_page.dart';
import '../features/publish/recipient_page.dart';
import '../features/publish/request_link.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NoCastAm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const HomePage(),
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '/');
        if (uri.path == '/r') {
          final code = uri.queryParameters['d'];
          final draft = code == null ? null : decodeRequestCode(code);
          if (draft != null) {
            return MaterialPageRoute(
              builder: (_) => RecipientPage(draft: draft),
              settings: settings,
            );
          }
        }
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: settings,
        );
      },
    );
  }
}
