import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'shared/services/navigation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Note: Firebase setup requires firebase_options.dart which is generated 
  // via 'flutterfire configure'. Initialize without options for now 
  // if you haven't run the configuration yet.
  try {
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  runApp(const CityGuideApp());
}

class CityGuideApp extends StatelessWidget {
  const CityGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'City Guide',
      theme: AppTheme.lightTheme,
      routerConfig: NavigationService.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
