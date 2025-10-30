import 'package:flutter_demo_shader_kit/feature/weather_app/weather_app.dart';
import 'package:get/get.dart';
import 'pages/showcase_home_page.dart';

class AppShowcaseRoutes {
  static const showcaseHome = '/';
  // static const projectDetail = '/detail';
  static const weatherApp = '/weather';
  static final routes = [
    GetPage(
      name: showcaseHome,
      page: () => ShowcaseHomePage(),
    ),
    GetPage(
      name: weatherApp,
      page: () => WeatherApp(),
    ),
    // GetPage(
    //   name: projectDetail,
    //   page: () => ProjectDetailPage(), // contoh placeholder
    // ),
  ];
}
