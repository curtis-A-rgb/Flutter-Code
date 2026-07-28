# Flutter Code

一个可在 Android、iOS、Web、Windows、macOS 和 Linux 使用的 Flutter 编程学习应用骨架。

## 已实现

- 首页与“继续学习”
- Python / Java 课程列表和课程详情
- 中文 / English 即时切换
- 单选、多选、判断、填空四类章节练习
- 完成课程、错题和收藏的本地存储
- 学习进度总览
- Python / Java 基础代码编辑器与离线演示运行器
- 跟随系统的浅色 / 深色模式
- 33 章 Python 基础课程与 12 章进阶课程
- 基础项目、爬虫、SQLite、数据分析和机器学习项目
- 自适应练习排序、难度标记和错题本
- Firebase 邮箱注册、登录、密码重置与跨设备进度同步
- 课程与练习离线 JSON 数据

> 演示运行器不是完整编译器。它可解析示例中的 Python `print(...)` 与 Java
> `System.out.println(...)`。生产版本建议将 Python 接入 Pyodide/WebView，将 Java
> 接入受隔离的 Judge0 等代码执行服务。

## 运行

1. 安装 Flutter 3.22 或更新稳定版。
2. 在本目录执行：

```bash
flutter pub get
flutter create . --platforms=android,ios,web,windows,macos,linux
flutter run
```

选择平台示例：

```bash
flutter run -d chrome
flutter run -d windows
flutter run -d android
```

`flutter create .` 只补充各平台的原生启动外壳，不会覆盖 `lib/`、`assets/` 和本
README 中的应用源码。

## 项目结构

```text
lib/
  main.dart                 应用入口、主题、底部导航
  models/course.dart        课程和练习数据模型
  services/app_state.dart   语言、收藏、进度、错题和本地存储
  screens/                  首页、课程、详情、练习、编辑器、进度
assets/data/courses.json           Java 示例内容
assets/data/python_courses.json    Python 核心基础课程
assets/data/python_foundation_expansion.json  基础扩展和项目
assets/data/python_advanced_courses.json      进阶课程和项目
```

## 扩充课程

在 `assets/data/courses.json` 的 `courses` 数组中复制一个课程对象并修改唯一 `id`。
每道练习的 `answer` 是字符串；单选题填写正确选项文本，判断题填写 `true` 或
`false`，填空题填写预期答案。

## 配置邮箱登录与云端进度

应用使用 Firebase Authentication 和 Cloud Firestore。未配置 Firebase 时会自动使用
游客模式，学习进度仍保存在当前设备。

1. 在 Firebase Console 创建项目并添加 Web 应用。
2. 在 Authentication 的登录方式中启用“电子邮件地址/密码”。
3. 创建 Cloud Firestore 数据库。
4. 将 `firestore.rules` 发布为数据库安全规则，确保用户只能读取自己的记录。
5. 复制 `firebase_config.example.json` 为 `firebase_config.json`，填写 Web 应用配置。
6. 使用配置构建：

```bash
flutter run -d chrome --dart-define-from-file=firebase_config.json
flutter build web --release --dart-define-from-file=firebase_config.json
```

`firebase_config.json` 不应提交到公开代码仓库。Firebase Web 配置本身不是服务账号
密钥，但仍应通过 Firebase 安全规则、授权域名和 App Check 保护应用。
