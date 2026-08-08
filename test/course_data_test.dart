import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<dynamic> loadAllCourses() {
    final base = jsonDecode(
      File('assets/data/courses.json').readAsStringSync(),
    )['courses'] as List;
    final pythonFiles = [
      'assets/data/python_courses.json',
      'assets/data/python_foundation_expansion.json',
      'assets/data/python_advanced_courses.json',
    ];
    final python = pythonFiles
        .expand(
          (path) =>
              jsonDecode(File(path).readAsStringSync())['courses'] as List,
        )
        .toList();
    final java = jsonDecode(
      File('assets/data/java_courses.json').readAsStringSync(),
    )['courses'] as List;
    return [
      ...python,
      ...java,
      ...base.where((course) =>
          course['language'] != 'Python' && course['language'] != 'Java'),
    ];
  }

  test('course ids and quiz ids are unique', () {
    final courses = loadAllCourses();
    final courseIds = courses.map((c) => c['id']).toList();
    final quizIds = courses.expand((c) => (c['quizzes'] as List).map((q) => q['id'])).toList();
    expect(courseIds.toSet().length, courseIds.length);
    expect(quizIds.toSet().length, quizIds.length);
  });

  test('Python curriculum has 33 foundation and 12 advanced lessons', () {
    final courses =
        loadAllCourses().where((course) => course['language'] == 'Python');
    final foundation =
        courses.where((course) => (course['track'] ?? 'foundation') == 'foundation');
    final advanced =
        courses.where((course) => course['track'] == 'advanced');
    expect(foundation.length, greaterThanOrEqualTo(33));
    expect(advanced.length, 12);
    for (final course in courses) {
      expect((course['objectivesZh'] as List).length, greaterThanOrEqualTo(2));
      expect((course['contentZh'] as List).length, greaterThanOrEqualTo(2));
      final quizzes = course['quizzes'] as List;
      expect(quizzes, isNotEmpty);
      for (final quiz in quizzes) {
        if (quiz['type'] == 'fill') {
          expect((quiz['answer'] as String).isNotEmpty, isTrue);
          continue;
        }
        final optionsZh = quiz['optionsZh'] as List;
        final optionsEn = quiz['optionsEn'] as List;
        expect(optionsZh.length, optionsEn.length);
        final indices = (quiz['answerIndices'] as List?) ??
            [quiz['answerIndex'] as int];
        for (final index in indices) {
          expect(index as int, inInclusiveRange(0, optionsZh.length - 1));
        }
      }
    }
  });

  test('Java curriculum has foundation, advanced, and project tracks', () {
    final courses = loadAllCourses()
        .where((course) => course['language'] == 'Java')
        .toList();
    expect(courses.length, 28);
    expect(courses.where((course) => course['track'] == 'foundation').length, 14);
    expect(courses.where((course) => course['track'] == 'advanced').length, 8);
    expect(courses.where((course) => course['isProject'] == true).length, 6);
    for (final course in courses) {
      expect((course['objectivesZh'] as List).length, greaterThanOrEqualTo(2));
      expect((course['objectivesEn'] as List).length, greaterThanOrEqualTo(2));
      expect((course['contentZh'] as List).length, greaterThanOrEqualTo(2));
      expect((course['contentEn'] as List).length, greaterThanOrEqualTo(2));
      final quizzes = course['quizzes'] as List;
      expect(quizzes, isNotEmpty);
      for (final quiz in quizzes) {
        if (quiz['type'] == 'fill') {
          expect((quiz['answer'] as String).isNotEmpty, isTrue);
          continue;
        }
        final optionsZh = quiz['optionsZh'] as List;
        final optionsEn = quiz['optionsEn'] as List;
        expect(optionsZh.length, optionsEn.length);
        final indices = (quiz['answerIndices'] as List?) ??
            [quiz['answerIndex'] as int];
        for (final index in indices) {
          expect(index as int, inInclusiveRange(0, optionsZh.length - 1));
        }
      }
    }
  });
}
