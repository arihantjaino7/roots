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
  String farmerName = '';
  String village = '';
  final Map<int, String> reviews = {};
  final Map<int, String> reviewReasons = {};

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
      title: 'ROOTS · Paper prototype',
      debugShowCheckedModeBanner: false,
      theme: sketchTheme(),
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
          if (constraints.maxWidth < 840) {
            return phone;
          }
          return _ReviewDesk(controller: controller, child: phone);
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
  static const subtitles = [
    'A warm, simple start',
    'One familiar number',
    'Only the essentials',
    'Learn. Share. Grow.',
    'One post, one decision',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvasColor,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
            child: Row(
              children: [
                const Brand(),
                const SizedBox(width: 20),
                Container(height: 22, width: 1, color: pencil),
                const SizedBox(width: 20),
                const Text(
                  'THE FIRST DRAFT',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const PaperTag('FLUTTER + DART'),
                const SizedBox(width: 12),
                const Text(
                  '01 / PAPER STUDY',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    color: mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: pencil),
          Expanded(
            child: LayoutBuilder(
              builder: (context, limits) => Row(
                children: [
                  SizedBox(
                    width: limits.maxWidth > 1180 ? 330 : 290,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(38, 34, 24, 24),
                      children: [
                        const Text(
                          'Made for\nthe hands\nthat grow.',
                          style: TextStyle(
                            fontSize: 38,
                            height: 1.12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'A quieter, easier app for our farming community.',
                          style: TextStyle(
                            color: mutedInk,
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'EXPLORE THE SCREENS',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w600,
                            color: mutedInk,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final page in AppScreen.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Material(
                              color: controller.screen == page
                                  ? wash
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                key: ValueKey('preview-${page.name}'),
                                onTap: () => controller.go(page),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 13,
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '0${page.index + 1}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: mutedInk,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          titles[page.index],
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight:
                                                controller.screen == page
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      if (controller.screen == page)
                                        const Icon(
                                          Icons.east_rounded,
                                          size: 17,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 25),
                        const Divider(color: pencil),
                        const SizedBox(height: 14),
                        const Text(
                          'Layout first. Personality next.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Large touch areas. Familiar words. Less typing. One clear next step.',
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedInk,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'UI demo only. No real sign-in or OTP. Use 9876543210 to explore. Sample posts and review decisions stay in memory.',
                          style: TextStyle(
                            fontSize: 12,
                            color: mutedInk,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 22,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '0${controller.screen.index + 1}   /   ${titles[controller.screen.index].toUpperCase()}',
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.5,
                              color: mutedInk,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(
                                maxWidth: 412,
                                maxHeight: 880,
                              ),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: paper,
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(color: ink, width: 1.6),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    offset: Offset(5, 8),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: child,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            subtitles[controller.screen.index],
                            style: const TextStyle(
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                              color: mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (limits.maxWidth > 1180)
                    SizedBox(
                      width: 240,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 35),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.rotate(
                              angle: -.04,
                              child: const Text(
                                'a few things\nwe believe in ↙',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            const _MarginNote(
                              '01',
                              'Recognise, don’t recall.',
                              'Every main action has an icon and a plain label.',
                            ),
                            const _MarginNote(
                              '02',
                              'Give it room.',
                              'Large type, 56+ dp buttons, and space for Hindi.',
                            ),
                            const _MarginNote(
                              '03',
                              'Keep it familiar.',
                              'A phone number to enter. No email or password to remember.',
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text(
              'ROOTS  /  EARLY INTERFACE EXPLORATION  /  SAMPLE CONTENT',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.8,
                color: mutedInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MarginNote extends StatelessWidget {
  const _MarginNote(this.number, this.title, this.text);
  final String number, title, text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(number, style: const TextStyle(fontSize: 11, color: mutedInk)),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: const TextStyle(fontSize: 13, height: 1.6, color: mutedInk),
        ),
      ],
    ),
  );
}
