import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'copy.dart';
import 'screens.dart';
import 'sketch.dart';

enum AppScreen { welcome, login, register, farmer, admin }

class AppController extends ChangeNotifier {
  AppController({this.screen = AppScreen.welcome, this.hindi = false});
  AppScreen screen;
  bool hindi;
  bool adminLogin = false;
  String farmerName = '', village = '';
  final Map<int, String> reviews = {}, reviewReasons = {};
  Copy get copy => Copy(hindi);
  void go(AppScreen next, {bool asAdmin = false}) {
    adminLogin = asAdmin;
    screen = next;
    notifyListeners();
  }

  void toggleLanguage() {
    hindi = !hindi;
    notifyListeners();
  }

  void enter({String name = '', String place = ''}) {
    farmerName = name.trim();
    village = place.trim();
    screen = adminLogin ? AppScreen.admin : AppScreen.farmer;
    notifyListeners();
  }

  void review(int id, String status, {String? reason}) {
    reviews[id] = status;
    if (reason != null) {
      reviewReasons[id] = reason;
    }
    notifyListeners();
  }

  void signOut() {
    farmerName = '';
    village = '';
    adminLogin = false;
    screen = AppScreen.welcome;
    notifyListeners();
  }
}

class RootsApp extends StatefulWidget {
  const RootsApp({
    super.key,
    this.initialScreen = AppScreen.welcome,
    this.initialHindi = false,
  });
  final AppScreen initialScreen;
  final bool initialHindi;
  @override
  State<RootsApp> createState() => _RootsAppState();
}

class _RootsAppState extends State<RootsApp> {
  late final controller = AppController(
    screen: widget.initialScreen,
    hindi: widget.initialHindi,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => MaterialApp(
      title: 'ROOTS · Organic study',
      debugShowCheckedModeBanner: false,
      theme: organicTheme(),
      locale: Locale(controller.hindi ? 'hi' : 'en'),
      supportedLocales: const [Locale('en'), Locale('hi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => CopyScope(
        copy: controller.copy,
        toggle: controller.toggleLanguage,
        child: child!,
      ),
      home: LayoutBuilder(
        builder: (context, constraints) {
          final phone = PopScope(
            canPop:
                controller.screen == AppScreen.welcome ||
                controller.screen == AppScreen.farmer ||
                controller.screen == AppScreen.admin,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                controller.go(AppScreen.welcome);
              }
            },
            child: switch (controller.screen) {
              AppScreen.welcome => WelcomeScreen(
                key: const ValueKey('welcome-screen'),
                controller: controller,
              ),
              AppScreen.login => LoginScreen(
                key: const ValueKey('login-screen'),
                controller: controller,
              ),
              AppScreen.register => RegisterScreen(
                key: const ValueKey('register-screen'),
                controller: controller,
              ),
              AppScreen.farmer => FarmerScreen(
                key: const ValueKey('farmer-screen'),
                controller: controller,
              ),
              AppScreen.admin => AdminScreen(
                key: const ValueKey('admin-screen'),
                controller: controller,
              ),
            },
          );
          return constraints.maxWidth < 840
              ? phone
              : _ReviewDesk(controller: controller, child: phone);
        },
      ),
    ),
  );
}

class _ReviewDesk extends StatelessWidget {
  const _ReviewDesk({required this.controller, required this.child});
  final AppController controller;
  final Widget child;
  static const titles = [
    'Opening',
    'Login',
    'Register',
    'Farmer dashboard',
    'Admin dashboard',
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          farmAsset,
          fit: BoxFit.cover,
          alignment: const Alignment(0, .4),
          excludeFromSemantics: true,
        ),
        const ColoredBox(color: Color(0x55213818)),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 16),
                child: Row(
                  children: [
                    const Brand(color: paper),
                    const SizedBox(width: 20),
                    const Text(
                      'A LITTLE SHARED WISDOM',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.8,
                        color: paper,
                      ),
                    ),
                    const Spacer(),
                    const PillTag('02 / ORGANIC STUDY', dark: true),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 285,
                            child: Container(
                              padding: const EdgeInsets.all(26),
                              decoration: BoxDecoration(
                                color: paper,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const PillTag('NATURALLY, TOGETHER.'),
                                    const SizedBox(height: 22),
                                    const Text(
                                      'GOOD\nTHINGS\nTAKE ROOT.',
                                      style: TextStyle(
                                        fontSize: 37,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: -1.7,
                                        height: 1.08,
                                      ),
                                    ),
                                    const SizedBox(height: 17),
                                    const Text(
                                      'A familiar place for farmers to share, learn and grow.',
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.6,
                                        color: mutedInk,
                                      ),
                                    ),
                                    const SizedBox(height: 23),
                                    const Divider(),
                                    const SizedBox(height: 12),
                                    for (final page in AppScreen.values)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 5,
                                        ),
                                        child: Material(
                                          color: controller.screen == page
                                              ? ink
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                          child: InkWell(
                                            key: ValueKey(
                                              'preview-${page.name}',
                                            ),
                                            onTap: () => controller.go(page),
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 13,
                                                  ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    '0${page.index + 1}',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color:
                                                          controller.screen ==
                                                              page
                                                          ? paper
                                                          : mutedInk,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Text(
                                                      titles[page.index],
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color:
                                                            controller.screen ==
                                                                page
                                                            ? paper
                                                            : ink,
                                                      ),
                                                    ),
                                                  ),
                                                  if (controller.screen == page)
                                                    const Icon(
                                                      Icons.east_rounded,
                                                      color: paper,
                                                      size: 16,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 19),
                                    const Divider(),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'Cream. Forest. A fresh start.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Generous buttons. Clear words. Hindi within reach.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.6,
                                        color: mutedInk,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Text(
                                      'UI demo · no real accounts or OTP. Try 9876543210. All data is illustrative.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.6,
                                        color: mutedInk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                          Expanded(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: PillTag(
                                    '0${controller.screen.index + 1} / ${titles[controller.screen.index].toUpperCase()}',
                                    dark: true,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      maxWidth: 412,
                                      maxHeight: 900,
                                    ),
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF152410),
                                      borderRadius: BorderRadius.circular(33),
                                      border: Border.all(
                                        color: paper.withValues(alpha: .7),
                                        width: 1.3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x33000000),
                                          blurRadius: 24,
                                          offset: Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(27),
                                      child: child,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 15),
                child: Text(
                  'ROOTS   /   FLUTTER + DART   /   REFERENCE STUDY 02   /   SAMPLE CONTENT',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.8,
                    color: paper,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
