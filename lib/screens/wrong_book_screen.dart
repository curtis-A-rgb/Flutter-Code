import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'quiz_screen.dart';

class WrongBookScreen extends StatelessWidget {
  const WrongBookScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final items = state.wrongQuestionDetails;
    return Scaffold(
      appBar: AppBar(title: Text(state.t('错题本', 'Wrong answers'))),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.task_alt, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      state.t(
                        '目前没有错题，继续保持！',
                        'No wrong answers yet. Keep going!',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${item.quiz.difficulty}'),
                    ),
                    title: Text(
                      state.isChinese
                          ? item.quiz.questionZh
                          : item.quiz.questionEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      state.isChinese
                          ? item.course.titleZh
                          : item.course.titleEn,
                    ),
                    trailing: const Icon(Icons.refresh),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          state: state,
                          course: item.course,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
