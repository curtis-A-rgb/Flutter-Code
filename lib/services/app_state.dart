import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/course.dart';
import 'cloud_auth_service.dart';

class AppState extends ChangeNotifier {
  final CloudAuthService cloud = CloudAuthService();
  bool isChinese = true;
  bool loading = true;
  bool cloudConfigured = false;
  bool cloudSyncing = false;
  User? currentUser;
  DateTime? lastCloudSync;
  String? cloudSyncError;
  List<Course> courses = [];
  Set<String> completed = {};
  Set<String> favorites = {};
  Set<String> wrongAnswers = {};

  String t(String zh, String en) => isChinese ? zh : en;

  Future<void> initialize() async {
    final baseRaw = await rootBundle.loadString('assets/data/courses.json');
    final pythonRaw =
        await rootBundle.loadString('assets/data/python_courses.json');
    final foundationRaw = await rootBundle
        .loadString('assets/data/python_foundation_expansion.json');
    final advancedRaw = await rootBundle
        .loadString('assets/data/python_advanced_courses.json');
    final javaRaw =
        await rootBundle.loadString('assets/data/java_courses.json');
    final baseDecoded = jsonDecode(baseRaw) as Map<String, dynamic>;
    final pythonDecoded = jsonDecode(pythonRaw) as Map<String, dynamic>;
    final foundationDecoded = jsonDecode(foundationRaw) as Map<String, dynamic>;
    final advancedDecoded = jsonDecode(advancedRaw) as Map<String, dynamic>;
    final javaDecoded = jsonDecode(javaRaw) as Map<String, dynamic>;
    final pythonItems = [
      ...(pythonDecoded['courses'] as List),
      ...(foundationDecoded['courses'] as List),
      ...(advancedDecoded['courses'] as List),
    ];
    final pythonCourses = pythonItems
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
    final javaCourses = (javaDecoded['courses'] as List)
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
    final otherCourses = (baseDecoded['courses'] as List)
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .where((course) => course.language != 'Python' && course.language != 'Java')
        .toList();
    courses = [...pythonCourses, ...javaCourses, ...otherCourses];
    final prefs = await SharedPreferences.getInstance();
    isChinese = prefs.getBool('isChinese') ?? true;
    completed = (prefs.getStringList('completed') ?? []).toSet();
    favorites = (prefs.getStringList('favorites') ?? []).toSet();
    wrongAnswers = (prefs.getStringList('wrongAnswers') ?? []).toSet();
    try {
      cloudConfigured = await cloud.initialize();
      if (cloudConfigured) {
        cloud.authChanges().listen(_handleAuthChange);
      }
    } catch (error) {
      cloudConfigured = false;
      cloudSyncError = error.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _handleAuthChange(User? user) async {
    currentUser = user;
    cloudSyncError = null;
    notifyListeners();
    if (user == null) return;
    cloudSyncing = true;
    notifyListeners();
    try {
      final data = await cloud.loadProgress(user.uid);
      if (data != null) {
        completed.addAll(List<String>.from(data['completed'] ?? const []));
        favorites.addAll(List<String>.from(data['favorites'] ?? const []));
        wrongAnswers
            .addAll(List<String>.from(data['wrongAnswers'] ?? const []));
        await _saveLocalProgress();
      }
      await _syncCloudProgress();
    } catch (error) {
      cloudSyncError = cloud.friendlyError(error, isChinese);
    } finally {
      cloudSyncing = false;
      notifyListeners();
    }
  }

  List<({Course course, Quiz quiz})> get wrongQuestionDetails {
    final result = <({Course course, Quiz quiz})>[];
    for (final course in courses) {
      for (final quiz in course.quizzes) {
        if (wrongAnswers.contains(quiz.id)) {
          result.add((course: course, quiz: quiz));
        }
      }
    }
    return result;
  }

  Course? nextCourseFor(Course current) {
    final sameLanguage = courses
        .where((course) => course.language == current.language)
        .toList();
    final index = sameLanguage.indexWhere((course) => course.id == current.id);
    if (index < 0 || index + 1 >= sameLanguage.length) return null;
    return sameLanguage[index + 1];
  }

  Future<void> toggleLanguage() async {
    isChinese = !isChinese;
    notifyListeners();
    (await SharedPreferences.getInstance()).setBool('isChinese', isChinese);
  }

  Future<void> toggleFavorite(String id) async {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
    (await SharedPreferences.getInstance())
        .setStringList('favorites', favorites.toList());
    await _syncCloudProgress();
  }

  Future<void> completeCourse(String id) async {
    completed.add(id);
    notifyListeners();
    (await SharedPreferences.getInstance())
        .setStringList('completed', completed.toList());
    await _syncCloudProgress();
  }

  Future<void> recordAnswer(String quizId, bool correct) async {
    correct ? wrongAnswers.remove(quizId) : wrongAnswers.add(quizId);
    notifyListeners();
    (await SharedPreferences.getInstance())
        .setStringList('wrongAnswers', wrongAnswers.toList());
    await _syncCloudProgress();
  }

  Future<void> _saveLocalProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setStringList('completed', completed.toList()),
      prefs.setStringList('favorites', favorites.toList()),
      prefs.setStringList('wrongAnswers', wrongAnswers.toList()),
    ]);
  }

  Future<void> _syncCloudProgress() async {
    final user = currentUser;
    if (!cloudConfigured || user == null) return;
    cloudSyncing = true;
    cloudSyncError = null;
    notifyListeners();
    try {
      await cloud.saveProgress(
        user: user,
        completed: completed,
        favorites: favorites,
        wrongAnswers: wrongAnswers,
      );
      lastCloudSync = DateTime.now();
    } catch (error) {
      cloudSyncError = cloud.friendlyError(error, isChinese);
    } finally {
      cloudSyncing = false;
      notifyListeners();
    }
  }

  Future<String?> register(String email, String password) async {
    try {
      await cloud.register(email: email.trim(), password: password);
      return null;
    } catch (error) {
      return cloud.friendlyError(error, isChinese);
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await cloud.signIn(email: email.trim(), password: password);
      return null;
    } catch (error) {
      return cloud.friendlyError(error, isChinese);
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await cloud.sendPasswordReset(email.trim());
      return null;
    } catch (error) {
      return cloud.friendlyError(error, isChinese);
    }
  }

  Future<void> signOut() => cloud.signOut();

  Future<void> syncNow() => _syncCloudProgress();

  double progressFor(String language) {
    final items = courses.where((course) => course.language == language).toList();
    if (items.isEmpty) return 0;
    return items.where((course) => completed.contains(course.id)).length /
        items.length;
  }
}
