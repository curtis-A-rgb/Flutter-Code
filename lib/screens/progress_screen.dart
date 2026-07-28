import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'wrong_book_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(state.t('学习进度', 'Learning progress'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        _ProgressTile(label: 'Python', value: state.progressFor('Python')),
        _ProgressTile(label: 'Java', value: state.progressFor('Java')),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _Metric(icon: Icons.check_circle_outline, value: state.completed.length,
            label: state.t('已完成课程', 'Lessons completed')),
          _Metric(icon: Icons.bookmark_outline, value: state.favorites.length,
            label: state.t('收藏', 'Favorites')),
          _Metric(
            icon: Icons.history_edu,
            value: state.wrongAnswers.length,
            label: state.t('错题本', 'Wrong answers'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WrongBookScreen(state: state),
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

class _ProgressTile extends StatelessWidget {
  const _ProgressTile({required this.label, required this.value});
  final String label;
  final double value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label, style: const TextStyle(fontWeight: FontWeight.bold)), Text('${(value * 100).round()}%')]),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: value),
      ]),
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });
  final IconData icon;
  final int value;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 155,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [Icon(icon), const SizedBox(height: 8),
            Text('$value', style: Theme.of(context).textTheme.headlineSmall),
            Text(label, textAlign: TextAlign.center)]),
        ),
      ),
    ),
  );
}
