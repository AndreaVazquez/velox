import 'package:flutter/material.dart';

import 'l10n/l10n.dart';
import 'l10n/lang.dart';
import 'screens/home_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/practice_hub_screen.dart';
import 'screens/progress_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class QuickCalcApp extends StatefulWidget {
  const QuickCalcApp({super.key, required this.state});

  final AppState state;

  @override
  State<QuickCalcApp> createState() => _QuickCalcAppState();
}

class _QuickCalcAppState extends State<QuickCalcApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The device language changed: follow it unless one was chosen.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (widget.state.language != null) return;
    setState(() {});
    widget.state.syncReminders();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          // Lesson content and worked solutions read the language from here.
          currentLang = state.lang;
          return MaterialApp(
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: state.themeMode,
            locale: Locale(currentLang.name),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final pages = [
      HomeScreen(onOpenTab: _open),
      const LearnScreen(),
      const PracticeHubScreen(),
      const ProgressScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) {
            AppScope.read(context).tap();
            _open(i);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.wb_sunny_outlined),
              selectedIcon: const Icon(Icons.wb_sunny_rounded),
              label: l.navToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_stories_outlined),
              selectedIcon: const Icon(Icons.auto_stories_rounded),
              label: l.navLessons,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bolt_outlined),
              selectedIcon: const Icon(Icons.bolt_rounded),
              label: l.navPractice,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights_rounded),
              label: l.navProgress,
            ),
          ],
        ),
      ),
    );
  }
}
