import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/app_state.dart';
import 'quiz_screen.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.state, required this.course});
  final AppState state;
  final Course course;

  @override
  Widget build(BuildContext context) {
    final paragraphs = state.isChinese ? course.contentZh : course.contentEn;
    final objectives =
        state.isChinese ? course.objectivesZh : course.objectivesEn;
    final projectSteps =
        state.isChinese ? course.projectStepsZh : course.projectStepsEn;
    final favorite = state.favorites.contains(course.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.isChinese ? course.titleZh : course.titleEn),
        actions: [
          IconButton(
            onPressed: () => state.toggleFavorite(course.id),
            icon: Icon(favorite ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text('${course.language} · ${course.level}')),
              Chip(
                avatar: const Icon(Icons.schedule, size: 18),
                label: Text('${course.durationMinutes} ${state.t('分钟', 'min')}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (objectives.isNotEmpty) ...[
            Text(
              state.t('本章目标', 'Learning objectives'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: objectives
                      .map(
                        (text) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Text(text)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              state.t('详细讲解', 'Lesson'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
          ],
          ...paragraphs.map((text) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          )),
          const SizedBox(height: 8),
          Text(state.t('代码示例', 'Code example'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xff111827),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(course.example,
              style: const TextStyle(color: Color(0xffe5e7eb), fontFamily: 'monospace', height: 1.5)),
          ),
          const SizedBox(height: 20),
          if (projectSteps.isNotEmpty) ...[
            Text(
              state.t('项目步骤', 'Project steps'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...List.generate(
              projectSteps.length,
              (index) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 15,
                  child: Text('${index + 1}'),
                ),
                title: Text(projectSteps[index]),
              ),
            ),
            if ((state.isChinese ? course.challengeZh : course.challengeEn)
                .isNotEmpty)
              Card(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '${state.t('挑战：', 'Challenge: ')}'
                    '${state.isChinese ? course.challengeZh : course.challengeEn}',
                  ),
                ),
              ),
            const SizedBox(height: 20),
          ],
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => QuizScreen(state: state, course: course),
            )),
            icon: const Icon(Icons.quiz_outlined),
            label: Text(state.t('开始章节练习', 'Start lesson quiz')),
          ),
        ],
      ),
    );
  }
}
