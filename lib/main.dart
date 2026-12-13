import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/app_check_bootstrap.dart';
import 'core/storage/local_storage_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = DefaultFirebaseOptions.isConfigured;
  if (firebaseReady) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Do not block first frame on Web reCAPTCHA/App Check network script fetches.
      unawaited(
        AppCheckBootstrap.activateIfConfigured(isConfigured: firebaseReady),
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase startup initialization skipped: $error');
      }
    }
  }

  final storage = await AppLocalStorageService.initialize();
  runApp(CotsworthApp(storage: storage));
}
