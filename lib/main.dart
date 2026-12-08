import 'package:flutter/material.dart';
import 'app/mladshiy_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MladshiyApp(enable3D: true));
}
