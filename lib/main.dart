import 'package:flutter/material.dart';
import 'package:luasku_app/utils/app_theme.dart';
import 'package:luasku_app/utils/progress_store.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressStore.i.init();
  runApp(const LuaskuApp());
}

class LuaskuApp extends StatelessWidget {
  const LuaskuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Luasku',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.terang,
      builder: (context, child) => DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFDCE8FA), Color(0xFFF8FAFF), Color(0xFFF1E4C9)])),
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SplashScreen(),
    );
  }
}
