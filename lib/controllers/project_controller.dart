import 'package:flutter_demo_shader_kit/route.dart';
import 'package:get/get.dart';
import '../models/project.dart';

class ProjectController extends GetxController {
  var projects = <Project>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  void loadProjects() {
    projects.assignAll([
      Project(title: 'Weather App', description: 'Weather app using flutter_shader_kit.', route: AppShowcaseRoutes.weatherApp),
      // Tambah contoh project showcase lain
    ]);
  }
}
