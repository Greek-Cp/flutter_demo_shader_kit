import 'package:flutter/material.dart';
import 'package:flutter_demo_shader_kit/controllers/project_controller.dart';
import 'package:flutter_demo_shader_kit/route.dart';
import 'package:get/get.dart';

void main() {
  Get.put(ProjectController());
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Showcase Project Flutter',
      initialRoute: AppShowcaseRoutes.showcaseHome,
      getPages: AppShowcaseRoutes.routes,
    );
  }
}
