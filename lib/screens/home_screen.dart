import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'lesson_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.openCourses});
  final AppState state;
  final VoidCallback openCourses;

  @override
  Widget build(BuildContext context) {
    final next = state.courses.firstWhere(
      (course) => !state.completed.contains(course.id),
      orElse: () => state.courses.first,
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(state.t('你好，学习者 👋', 'Hello, learner 👋'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(state.t('每天一小步，写出真正能运行的代码。', 'Small steps every day. Build code that works.')),
        const SizedBox(height: 24),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(state.t('继续学习', 'Continue learning'), style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(state.isChinese ? next.titleZh : next.titleEn,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => LessonScreen(state: state, course: next),
                )),
                child: Text(state.t('打开课程', 'Open lesson')),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _LanguageCard(state: state, language: 'Python')),
          const SizedBox(width: 12),
          Expanded(child: _LanguageCard(state: state, language: 'Java')),
        ]),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: openCourses,
          icon: const Icon(Icons.arrow_forward),
          label: Text(state.t('浏览全部课程', 'Browse all courses')),
        ),
      ],
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.state, required this.language});
  final AppState state;
  final String language;

  @override
  Widget build(BuildContext context) {
    final progress = state.progressFor(language);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(language, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 8),
          Text('${(progress * 100).round()}%'),
        ]),
      ),
    );
  }
}
