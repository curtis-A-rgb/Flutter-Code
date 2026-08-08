import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'lesson_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, required this.state});
  final AppState state;
  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String language = 'Python';
  String track = 'all';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final courses = s.courses.where((course) {
      if (course.language != language) return false;
      if (track == 'project') return course.isProject;
      return track == 'all' || course.track == track;
    }).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Python', label: Text('Python')),
            ButtonSegment(value: 'Java', label: Text('Java')),
          ],
          selected: {language},
            onSelectionChanged: (value) => setState(() {
              language = value.first;
              track = 'all';
            }),
          ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            _TrackChip(value: 'all', label: s.t('全部', 'All'), selected: track, onSelected: _selectTrack),
            _TrackChip(value: 'foundation', label: s.t('基础', 'Foundation'), selected: track, onSelected: _selectTrack),
            _TrackChip(value: 'advanced', label: s.t('进阶', 'Advanced'), selected: track, onSelected: _selectTrack),
            _TrackChip(value: 'project', label: s.t('项目', 'Projects'), selected: track, onSelected: _selectTrack),
          ],
        ),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            final done = s.completed.contains(course.id);
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: done ? const Icon(Icons.check) : Text('${index + 1}')),
                title: Text(s.isChinese ? course.titleZh : course.titleEn),
                subtitle: Text(
                  '${s.isChinese ? course.summaryZh : course.summaryEn}\n'
                  '${course.level} · ${course.durationMinutes} ${s.t('分钟', 'min')}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => LessonScreen(state: s, course: course),
                )),
              ),
            );
          },
        ),
      ),
    ]);
  }

  void _selectTrack(String value) => setState(() => track = value);
}

class _TrackChip extends StatelessWidget {
  const _TrackChip({
    required this.value,
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String value;
  final String label;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: value == selected,
        onSelected: (_) => onSelected(value),
      ),
    );
  }
}
