import 'package:flutter/material.dart';
import '../services/app_state.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.state});
  final AppState state;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool registerMode = false;
  bool busy = false;
  bool obscure = true;
  String? message;
  bool messageIsError = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final s = widget.state;
    if (email.text.trim().isEmpty || !email.text.contains('@')) {
      showMessage(s.t('请输入有效邮箱。', 'Enter a valid email.'), true);
      return;
    }
    if (password.text.length < 6) {
      showMessage(s.t('密码至少需要6个字符。', 'Use at least 6 characters.'), true);
      return;
    }
    if (registerMode && password.text != confirmPassword.text) {
      showMessage(s.t('两次密码不一致。', 'Passwords do not match.'), true);
      return;
    }
    setState(() => busy = true);
    final error = registerMode
        ? await s.register(email.text, password.text)
        : await s.signIn(email.text, password.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (error != null) {
      showMessage(error, true);
    } else if (registerMode) {
      showMessage(
        s.t(
          '注册成功。验证邮件已发送，学习进度会自动同步。',
          'Registered. A verification email was sent and progress will sync.',
        ),
        false,
      );
    }
  }

  void showMessage(String text, bool error) {
    setState(() {
      message = text;
      messageIsError = error;
    });
  }

  Future<void> forgotPassword() async {
    final s = widget.state;
    if (email.text.trim().isEmpty) {
      showMessage(s.t('请先输入邮箱。', 'Enter your email first.'), true);
      return;
    }
    setState(() => busy = true);
    final error = await s.resetPassword(email.text);
    if (!mounted) return;
    setState(() => busy = false);
    showMessage(
      error ??
          s.t(
            '密码重置邮件已发送。',
            'A password reset email has been sent.',
          ),
      error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (!s.cloudConfigured) {
      return _CloudSetupNotice(state: s);
    }
    if (s.currentUser != null) {
      return _SignedInView(state: s);
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        Icon(
          registerMode ? Icons.person_add_alt_1 : Icons.lock_outline,
          size: 56,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          registerMode ? s.t('创建账号', 'Create account') : s.t('邮箱登录', 'Email sign in'),
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          s.t(
            '登录后可在不同设备同步课程进度、收藏和错题。',
            'Sign in to sync lessons, favorites, and mistakes across devices.',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            labelText: s.t('邮箱', 'Email'),
            prefixIcon: const Icon(Icons.email_outlined),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: password,
          obscureText: obscure,
          autofillHints: registerMode
              ? const [AutofillHints.newPassword]
              : const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: s.t('密码', 'Password'),
            prefixIcon: const Icon(Icons.password),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
            ),
          ),
        ),
        if (registerMode) ...[
          const SizedBox(height: 14),
          TextField(
            controller: confirmPassword,
            obscureText: obscure,
            decoration: InputDecoration(
              labelText: s.t('确认密码', 'Confirm password'),
              prefixIcon: const Icon(Icons.password),
              border: const OutlineInputBorder(),
            ),
          ),
        ],
        if (message != null) ...[
          const SizedBox(height: 14),
          Text(
            message!,
            style: TextStyle(
              color: messageIsError
                  ? Theme.of(context).colorScheme.error
                  : Colors.green,
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: busy ? null : submit,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(registerMode ? s.t('注册', 'Register') : s.t('登录', 'Sign in')),
          ),
        ),
        if (!registerMode)
          TextButton(
            onPressed: busy ? null : forgotPassword,
            child: Text(s.t('忘记密码？', 'Forgot password?')),
          ),
        const Divider(height: 28),
        TextButton(
          onPressed: busy
              ? null
              : () => setState(() {
                    registerMode = !registerMode;
                    message = null;
                  }),
          child: Text(
            registerMode
                ? s.t('已有账号？返回登录', 'Already registered? Sign in')
                : s.t('没有账号？免费注册', 'New here? Create an account'),
          ),
        ),
      ],
    );
  }
}

class _SignedInView extends StatelessWidget {
  const _SignedInView({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 16),
        Text(
          user.email ?? state.t('学习者', 'Learner'),
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          user.emailVerified
              ? state.t('邮箱已验证', 'Email verified')
              : state.t('验证邮件已发送，请检查邮箱', 'Check your inbox to verify your email'),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: state.cloudSyncing
                ? const CircularProgressIndicator()
                : const Icon(Icons.cloud_done_outlined),
            title: Text(state.t('云端学习进度', 'Cloud learning progress')),
            subtitle: Text(
              state.cloudSyncError ??
                  (state.lastCloudSync == null
                      ? state.t('等待首次同步', 'Waiting for first sync')
                      : state.t('已经同步', 'Synced')),
            ),
            trailing: IconButton(
              onPressed: state.cloudSyncing ? null : state.syncNow,
              icon: const Icon(Icons.sync),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: state.signOut,
          icon: const Icon(Icons.logout),
          label: Text(state.t('退出登录', 'Sign out')),
        ),
      ],
    );
  }
}

class _CloudSetupNotice extends StatelessWidget {
  const _CloudSetupNotice({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 54),
                const SizedBox(height: 16),
                Text(
                  state.t('云端登录尚未配置', 'Cloud sign-in is not configured'),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  state.t(
                    '游客模式仍可正常学习并保存在当前设备。配置 Firebase 后即可使用邮箱登录与跨设备同步。',
                    'Guest learning still works on this device. Configure Firebase to enable email sign-in and cross-device sync.',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
