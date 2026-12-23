import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'demo.dart';
import 'i18n.dart';
import 'screens/exercises.dart';
import 'screens/home.dart';
import 'screens/more.dart';
import 'screens/programs.dart';
import 'screens/progress.dart';
import 'screens/workout.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final String shot = demoShot();
  final AppStore store = AppStore.instance;
  await store.load();
  if (shot.isNotEmpty) {
    seedDemo(store, targetFor(shot).lang);
  }
  runApp(TamreenApp(shot: shot));
}

class TamreenApp extends StatelessWidget {
  const TamreenApp({super.key, required this.shot});

  final String shot;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (BuildContext context, Widget? _) {
        final AppStore store = AppStore.instance;
        final DemoTarget? target = shot.isEmpty ? null : targetFor(shot);
        final String lang = target?.lang ?? store.settings.lang;
        final String themeName = target?.theme ?? store.settings.theme;
        I18n.lang = lang;
        setStoreLang(lang);
        final Brightness platform =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final bool dark = themeName == 'dark' ||
            (themeName == 'system' && platform == Brightness.dark);

        return MaterialApp(
          title: I18n.t('تَمرين', 'Tamreen'),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(dark),
          locale: Locale(lang),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: target == null
              ? const HomeShell()
              : _DemoHost(target: target),
        );
      },
    );
  }
}

class _DemoHost extends StatelessWidget {
  const _DemoHost({required this.target});

  final DemoTarget target;

  @override
  Widget build(BuildContext context) {
    switch (target.screen) {
      case 'workout':
        return const WorkoutScreen(demoRest: 38);
      case 'stats':
        return const ProgressScreen();
      case 'home':
      default:
        return const HomeShell();
    }
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(onOpenTab: (int i) => setState(() => _index = i)),
          const ProgramsScreen(),
          const ExercisesScreen(),
          const ProgressScreen(),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: lineColor(context))),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (int i) => setState(() => _index = i),
          destinations: <Widget>[
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: I18n.t('الرئيسية', 'Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.view_agenda_outlined),
              selectedIcon: const Icon(Icons.view_agenda_rounded),
              label: I18n.t('البرامج', 'Programs'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.fitness_center_outlined),
              selectedIcon: const Icon(Icons.fitness_center_rounded),
              label: I18n.t('التمارين', 'Exercises'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.show_chart_outlined),
              selectedIcon: const Icon(Icons.show_chart_rounded),
              label: I18n.t('التقدم', 'Progress'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: I18n.t('المزيد', 'More'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps the theme colours available to plain widgets that cannot reach the
/// Theme extension, and re-exports the palette for convenience.
const Color kInk = C.ink;
