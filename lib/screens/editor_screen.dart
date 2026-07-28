import 'package:flutter/material.dart';
import '../services/app_state.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.state});
  final AppState state;
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  String language = 'Python';
  late final TextEditingController controller;
  String output = '';

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: 'print("Hello, Flutter Code!")');
  }

  void changeLanguage(String value) {
    setState(() {
      language = value;
      output = '';
      controller.text = value == 'Python'
          ? 'print("Hello, Flutter Code!")'
          : 'public class Main {\n  public static void main(String[] args) {\n    System.out.println("Hello, Flutter Code!");\n  }\n}';
    });
  }

  void runDemo() {
    final pattern = language == 'Python'
        ? RegExp(r'''print\s*\(\s*["'](.*?)["']\s*\)''')
        : RegExp(r'''System\.out\.println\s*\(\s*["'](.*?)["']\s*\)''');
    final matches = pattern.allMatches(controller.text).map((m) => m.group(1)).join('\n');
    setState(() => output = matches.isEmpty
        ? widget.state.t('演示运行器仅支持输出字符串。', 'The demo runner supports string output only.')
        : matches);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Python', label: Text('Python')),
            ButtonSegment(value: 'Java', label: Text('Java')),
          ],
          selected: {language},
          onSelectionChanged: (value) => changeLanguage(value.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller,
          minLines: 10,
          maxLines: 18,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: InputDecoration(
            labelText: s.t('代码', 'Code'),
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: FilledButton.icon(
            onPressed: runDemo, icon: const Icon(Icons.play_arrow), label: Text(s.t('运行', 'Run')))),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => changeLanguage(language),
            child: Text(s.t('重置', 'Reset')),
          ),
        ]),
        const SizedBox(height: 16),
        Text(s.t('输出', 'Output'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(minHeight: 90),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xff111827), borderRadius: BorderRadius.circular(12)),
          child: SelectableText(output.isEmpty ? s.t('尚未运行', 'Not run yet') : output,
            style: const TextStyle(color: Colors.white, fontFamily: 'monospace')),
        ),
      ],
    );
  }
}
