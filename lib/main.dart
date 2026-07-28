import 'package:flutter/material.dart';
import 'services/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/account_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  runApp(FlutterCodeApp(state: state));
  state.initialize();
}

class FlutterCodeApp extends StatelessWidget {
  const FlutterCodeApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Code',
        themeMode: ThemeMode.system,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3859e8)),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff8da2ff),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: state.loading
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : AppShell(state: state),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state});
  final AppState state;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = [
      HomeScreen(state: s, openCourses: () => setState(() => index = 1)),
      CoursesScreen(state: s),
      EditorScreen(state: s),
      ProgressScreen(state: s),
      AccountScreen(state: s),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Code', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: s.toggleLanguage,
            icon: const Icon(Icons.language),
            label: Text(s.isChinese ? 'EN' : '中文'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: s.t('首页', 'Home')),
          NavigationDestination(icon: const Icon(Icons.school_outlined), label: s.t('课程', 'Courses')),
          NavigationDestination(icon: const Icon(Icons.code), label: s.t('编辑器', 'Editor')),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), label: s.t('进度', 'Progress')),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: s.t('账号', 'Account')),
        ],
      ),
    );
  }
}
