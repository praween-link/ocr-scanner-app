import 'package:flutter/material.dart';
import 'core/dependency_injection.dart';
import 'routers/app_router.dart';
import 'constants/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OCR Scanner',
      theme: AppThemeData.light,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
