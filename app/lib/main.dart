import 'package:flutter/material.dart';

import 'platform/photo_store_stub.dart'
    if (dart.library.io) 'platform/photo_store_io.dart';
import 'ui/app_controller.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController.createDefault(
    photoStore: createPlatformPhotoStore(),
  );
  await controller.init();
  runApp(JalSaakshiApp(controller: controller));
}

class JalSaakshiApp extends StatelessWidget {
  const JalSaakshiApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JalSaakshi',
      debugShowCheckedModeBanner: false,
      theme: JalTheme.light,
      home: HomeScreen(controller: controller),
    );
  }
}
