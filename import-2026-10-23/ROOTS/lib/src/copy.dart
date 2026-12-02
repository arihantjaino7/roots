import 'package:flutter/material.dart';

/// The interface uses a small, explicit vocabulary in both preview languages.
class Copy {
  const Copy(this.hindi);
  final bool hindi;
  String call(String english, String hindiText) => hindi ? hindiText : english;
}

class CopyScope extends InheritedWidget {
  const CopyScope({
    super.key,
    required this.copy,
    required this.toggle,
    required super.child,
  });

  final Copy copy;
  final VoidCallback toggle;

  static CopyScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CopyScope>()!;

  @override
  bool updateShouldNotify(CopyScope oldWidget) =>
      oldWidget.copy.hindi != copy.hindi;
}
