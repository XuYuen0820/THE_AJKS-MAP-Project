// Path: lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/dependencies.dart' as di;
import 'core/services/auth_service.dart';
import 'firebase_options.dart';

void main() async {
  // Ref: Flutter Docs & Firebase Auth > Get started (.docs/firebase/auth-start.md)
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Ref: 08_mvvm.md > Discussion #5 (Setup Service Locator before runApp)
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  di.init();
  await di.dependency<AuthService>().configureWebPersistence();

  runApp(const ExoraApp());
}
