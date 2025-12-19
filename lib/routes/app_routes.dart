import 'package:flutter/material.dart';

import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/timer/timer_screen.dart';
import '../screens/add_session/add_session_screen.dart';
import '../screens/books/books_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/export/export_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../widgets/common/animated_page_transition.dart';

class AppRoutes {
  static const String onboardingCheck = '/'; 
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String timer = '/timer';
  static const String addSession = '/add_session';
  static const String books = '/books';
  static const String history = '/history';
  static const String export = '/export';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    Widget page;
   switch (settings.name) {
  case AppRoutes.onboardingCheck:
    page = const OnboardingScreen();
    break;
  case AppRoutes.onboarding:
    page = const OnboardingScreen();
    break;
  case AppRoutes.home:
    page = const HomeScreen();
    break;
  case AppRoutes.timer:
    page = const TimerScreen();
    break;
  case AppRoutes.addSession:
    page = const AddSessionScreen();
    break;
  case AppRoutes.books:
    page = const BooksScreen();
    break;
  case AppRoutes.history:
    page = const HistoryScreen();
    break;
  case AppRoutes.export:
    page = const ExportScreen();
    break;
  case AppRoutes.settings:
    page = const SettingsScreen();
    break;
  default:
    page = const HomeScreen();
    break;
}

    return PageRouteBuilder(
      pageBuilder: (_, animation, secondaryAnimation) => AnimatedPageTransition(
        animation: animation,
        child: page,
      ),
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 350),
    );
  }
}
