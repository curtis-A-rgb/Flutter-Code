class Quiz {
  const Quiz({
    required this.id,
    required this.type,
    required this.questionZh,
    required this.questionEn,
    required this.options,
    required this.optionsZh,
    required this.optionsEn,
    required this.answer,
    required this.answers,
    required this.answerIndices,
    required this.hintZh,
    required this.hintEn,
    required this.explanationZh,
    required this.explanationEn,
    required this.difficulty,
    required this.code,
    required this.skillTag,
  });

  final String id;
  final String type;
  final String questionZh;
  final String questionEn;
  final List<String> options;
  final List<String> optionsZh;
  final List<String> optionsEn;
  final String answer;
  final List<String> answers;
  final List<int> answerIndices;
  final String hintZh;
  final String hintEn;
  final String explanationZh;
  final String explanationEn;
  final int difficulty;
  final String code;
  final String skillTag;

  List<String> localizedOptions(bool isChinese) {
    final localized = isChinese ? optionsZh : optionsEn;
    return localized.isNotEmpty ? localized : options;
  }

  bool isCorrect(Set<int> selectedIndices, String input) {
    if (type == 'fill') {
      final normalized = input.trim().toLowerCase().replaceAll(' ', '');
      final accepted = answers.isNotEmpty ? answers : [answer];
      return accepted.any(
        (item) => item.trim().toLowerCase().replaceAll(' ', '') == normalized,
      );
    }
    if (answerIndices.isNotEmpty) {
      return selectedIndices.length == answerIndices.length &&
          selectedIndices.containsAll(answerIndices);
    }
    if (selectedIndices.isEmpty) return false;
    return options[selectedIndices.first].toLowerCase() == answer.toLowerCase();
  }

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'] as String,
        type: json['type'] as String,
        questionZh: json['questionZh'] as String,
        questionEn: json['questionEn'] as String,
        options: List<String>.from(json['options'] ?? const []),
        optionsZh: List<String>.from(json['optionsZh'] ?? const []),
        optionsEn: List<String>.from(json['optionsEn'] ?? const []),
        answer: json['answer'].toString(),
        answers: List<String>.from(json['answers'] ?? const []),
        answerIndices: List<int>.from(json['answerIndices'] ??
            (json['answerIndex'] == null ? const [] : [json['answerIndex']])),
        hintZh: json['hintZh'] as String? ?? '回顾本章示例。',
        hintEn: json['hintEn'] as String? ?? 'Review the lesson example.',
        explanationZh: json['explanationZh'] as String? ?? '',
        explanationEn: json['explanationEn'] as String? ?? '',
        difficulty: json['difficulty'] as int? ?? 1,
        code: json['code'] as String? ?? '',
        skillTag: json['skillTag'] as String? ?? '',
      );
}

class Course {
  const Course({
    required this.id,
    required this.language,
    required this.level,
    required this.titleZh,
    required this.titleEn,
    required this.summaryZh,
    required this.summaryEn,
    required this.durationMinutes,
    required this.objectivesZh,
    required this.objectivesEn,
    required this.contentZh,
    required this.contentEn,
    required this.example,
    required this.quizzes,
    required this.track,
    required this.stage,
    required this.isProject,
    required this.prerequisiteIds,
    required this.tags,
    required this.projectStepsZh,
    required this.projectStepsEn,
    required this.challengeZh,
    required this.challengeEn,
  });

  final String id;
  final String language;
  final String level;
  final String titleZh;
  final String titleEn;
  final String summaryZh;
  final String summaryEn;
  final int durationMinutes;
  final List<String> objectivesZh;
  final List<String> objectivesEn;
  final List<String> contentZh;
  final List<String> contentEn;
  final String example;
  final List<Quiz> quizzes;
  final String track;
  final String stage;
  final bool isProject;
  final List<String> prerequisiteIds;
  final List<String> tags;
  final List<String> projectStepsZh;
  final List<String> projectStepsEn;
  final String challengeZh;
  final String challengeEn;

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id'] as String,
        language: json['language'] as String,
        level: json['level'] as String,
        titleZh: json['titleZh'] as String,
        titleEn: json['titleEn'] as String,
        summaryZh: json['summaryZh'] as String,
        summaryEn: json['summaryEn'] as String,
        durationMinutes: json['durationMinutes'] as int? ?? 15,
        objectivesZh: List<String>.from(json['objectivesZh'] ?? const []),
        objectivesEn: List<String>.from(json['objectivesEn'] ?? const []),
        contentZh: List<String>.from(json['contentZh']),
        contentEn: List<String>.from(json['contentEn']),
        example: json['example'] as String,
        quizzes: (json['quizzes'] as List)
            .map((item) => Quiz.fromJson(item as Map<String, dynamic>))
            .toList(),
        track: json['track'] as String? ?? 'foundation',
        stage: json['stage'] as String? ?? '基础',
        isProject: json['isProject'] as bool? ?? false,
        prerequisiteIds:
            List<String>.from(json['prerequisiteIds'] ?? const []),
        tags: List<String>.from(json['tags'] ?? const []),
        projectStepsZh:
            List<String>.from(json['projectStepsZh'] ?? const []),
        projectStepsEn:
            List<String>.from(json['projectStepsEn'] ?? const []),
        challengeZh: json['challengeZh'] as String? ?? '',
        challengeEn: json['challengeEn'] as String? ?? '',
      );
}
