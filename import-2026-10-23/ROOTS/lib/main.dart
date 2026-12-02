import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/api.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RootsApp(api: RootsApi()));
}
