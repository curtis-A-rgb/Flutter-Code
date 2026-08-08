import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/app_state.dart';
import 'lesson_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.course});
  final AppState state;
  final Course course;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  late final List<Quiz> sessionQuizzes;
  Set<int> selectedIndices = {};
  final input = TextEditingController();
  bool? correct;
  bool showExplanation = false;
  bool completedView = false;

  @override
  void initState() {
    super.initState();
    sessionQuizzes = [...widget.course.quizzes]
      ..sort((a, b) {
        final aWrong = widget.state.wrongAnswers.contains(a.id) ? 0 : 1;
        final bWrong = widget.state.wrongAnswers.contains(b.id) ? 0 : 1;
        if (aWrong != bWrong) return aWrong.compareTo(bWrong);
        return a.difficulty.compareTo(b.difficulty);
      });
  }

  void submit() {
    final quiz = sessionQuizzes[index];
    final isCorrect = quiz.isCorrect(selectedIndices, input.text);
    widget.state.recordAnswer(quiz.id, isCorrect);
    setState(() => correct = isCorrect);
  }

  void next() {
    if (index == sessionQuizzes.length - 1) {
      widget.state.completeCourse(widget.course.id);
      setState(() => completedView = true);
      return;
    }
    setState(() {
      index++;
      selectedIndices = {};
      input.clear();
      correct = null;
      showExplanation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (completedView) return _buildCompletionView(context, s);
    final quiz = sessionQuizzes[index];
    final question = s.isChinese ? quiz.questionZh : quiz.questionEn;
    final options = quiz.localizedOptions(s.isChinese);
    return Scaffold(
      appBar: AppBar(title: Text('${s.t('自适应练习', 'Adaptive quiz')} ${index + 1}/${sessionQuizzes.length}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          LinearProgressIndicator(value: (index + 1) / sessionQuizzes.length),
          const SizedBox(height: 24),
          Row(
            children: [
              Chip(
                label: Text(
                  '${s.t('难度', 'Difficulty')} ${'●' * quiz.difficulty}${'○' * (3 - quiz.difficulty)}',
                ),
              ),
              if (quiz.skillTag.isNotEmpty) ...[
                const SizedBox(width: 8),
                Chip(label: Text(quiz.skillTag)),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(question, style: Theme.of(context).textTheme.titleLarge),
          if (quiz.code.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xff111827),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                quiz.code,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (quiz.type == 'fill')
            TextField(controller: input, decoration: InputDecoration(
              border: const OutlineInputBorder(), hintText: s.t('输入答案', 'Type your answer')))
          else if (quiz.type == 'multiple')
            ...List.generate(options.length, (optionIndex) {
              return CheckboxListTile(
                value: selectedIndices.contains(optionIndex),
                title: Text(options[optionIndex]),
                onChanged: correct == null
                    ? (checked) => setState(() {
                          checked == true
                              ? selectedIndices.add(optionIndex)
                              : selectedIndices.remove(optionIndex);
                        })
                    : null,
              );
            })
          else
            ...List.generate(options.length, (optionIndex) {
              final isSelected = selectedIndices.contains(optionIndex);
              return ListTile(
                selected: isSelected,
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(options[optionIndex]),
                onTap: correct == null
                    ? () => setState(() => selectedIndices = {optionIndex})
                    : null,
              );
            }),
          const SizedBox(height: 16),
          if (correct == null)
            FilledButton(onPressed: submit, child: Text(s.t('提交答案', 'Submit answer')))
          else ...[
            Card(
              color: correct! ? Colors.green.withValues(alpha: .15) : Colors.orange.withValues(alpha: .15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(correct!
                  ? s.t('回答正确！', 'Correct!')
                  : '${s.t('再想一想。提示：', 'Try again. Hint: ')}${s.isChinese ? quiz.hintZh : quiz.hintEn}'),
              ),
            ),
            if (!correct!)
              TextButton(
                onPressed: () => setState(() => showExplanation = true),
                child: Text(s.t('查看讲解', 'View explanation')),
              ),
            if (showExplanation)
              Text(s.isChinese ? quiz.explanationZh : quiz.explanationEn),
            const SizedBox(height: 8),
            FilledButton(onPressed: next, child: Text(
              index == sessionQuizzes.length - 1 ? s.t('完成', 'Finish') : s.t('下一题', 'Next'))),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionView(BuildContext context, AppState state) {
    final nextCourse = state.nextCourseFor(widget.course);
    final nextTitle = nextCourse == null
        ? ''
        : (state.isChinese ? nextCourse.titleZh : nextCourse.titleEn);
    return Scaffold(
      appBar: AppBar(
        title: Text(state.t('练习完成', 'Practice complete')),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.celebration_outlined,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      state.t('本节练习已完成！', 'Lesson practice completed!'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      nextCourse == null
                          ? state.t(
                              '你已经完成这个语言的全部课程。',
                              'You completed all lessons for this language.',
                            )
                          : state.t(
                              '准备好继续学习下一阶段了吗？',
                              'Ready to continue to the next stage?',
                            ),
                      textAlign: TextAlign.center,
                    ),
                    if (nextCourse != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${state.t('下一节：', 'Next: ')}$nextTitle',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (nextCourse != null)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LessonScreen(
                                state: state,
                                course: nextCourse,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(
                            state.t('进入下一阶段', 'Continue to next stage'),
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          state.t('返回课程', 'Back to courses'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
