import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_runtime_config.dart';

class CloudAuthService {
  bool _initialized = false;

  bool get isInitialized => _initialized;
  User? get currentUser =>
      _initialized ? FirebaseAuth.instance.currentUser : null;

  Future<bool> initialize() async {
    if (!FirebaseRuntimeConfig.isConfigured) return false;
    await Firebase.initializeApp(options: FirebaseRuntimeConfig.options);
    _initialized = true;
    return true;
  }

  Stream<User?> authChanges() {
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    await credential.user?.sendEmailVerification();
    return credential;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();

  Future<void> sendPasswordReset(String email) {
    return FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  Future<Map<String, dynamic>?> loadProgress(String uid) async {
    final snapshot =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return snapshot.data();
  }

  Future<void> saveProgress({
    required User user,
    required Set<String> completed,
    required Set<String> favorites,
    required Set<String> wrongAnswers,
  }) {
    return FirebaseFirestore.instance.collection('users').doc(user.uid).set(
      {
        'email': user.email,
        'completed': completed.toList()..sort(),
        'favorites': favorites.toList()..sort(),
        'wrongAnswers': wrongAnswers.toList()..sort(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  String friendlyError(Object error, bool isChinese) {
    if (error is! FirebaseAuthException) {
      return isChinese ? '操作失败，请检查网络后重试。' : 'Something went wrong. Check your connection.';
    }
    final messages = <String, List<String>>{
      'invalid-email': ['邮箱格式不正确。', 'The email address is invalid.'],
      'weak-password': ['密码至少需要6个字符。', 'Use a password of at least 6 characters.'],
      'email-already-in-use': ['这个邮箱已经注册。', 'This email is already registered.'],
      'user-not-found': ['找不到这个邮箱账号。', 'No account was found for this email.'],
      'wrong-password': ['密码不正确。', 'The password is incorrect.'],
      'invalid-credential': ['邮箱或密码不正确。', 'The email or password is incorrect.'],
      'too-many-requests': ['尝试次数过多，请稍后再试。', 'Too many attempts. Try again later.'],
      'network-request-failed': ['网络连接失败。', 'The network request failed.'],
    };
    final pair = messages[error.code];
    if (pair != null) return pair[isChinese ? 0 : 1];
    return error.message ??
        (isChinese ? '登录服务暂时不可用。' : 'Authentication is unavailable.');
  }
}
