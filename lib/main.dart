import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'providers/theme_provider.dart';
import 'providers/onboarding_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System UI overlay style: status bar and navigation bar colors
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const ProviderScope(child: ReadFocusApp()));
}

class ReadFocusApp extends ConsumerWidget {
  const ReadFocusApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReadFocus',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      initialRoute: AppRoutes.onboardingCheck,
      onGenerateRoute: AppRoutes.generateRoute,
      localizationsDelegates: const [
        // intl localization delegates can be added here if needed
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
      builder: (context, child) {
        // Apply Google Fonts Inter globally
        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
          ),
          child: child!,
        );
      },
    );
  }
}
