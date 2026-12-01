import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/app_check_bootstrap.dart';
import 'core/storage/local_storage_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = DefaultFirebaseOptions.isConfigured;
  if (firebaseReady) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AppCheckBootstrap.activateIfConfigured(isConfigured: firebaseReady);
  }

  final storage = await AppLocalStorageService.initialize();
  runApp(CotsworthApp(storage: storage));
}
