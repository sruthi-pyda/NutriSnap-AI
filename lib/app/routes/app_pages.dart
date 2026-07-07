import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:thalai/app/views/authentication/login_page.dart';
import '../bindings/login_binding.dart';
import '../views/home/scan_your_thali_page.dart';
import '../views/onboarding/hero_page.dart';
import '../bindings/home_binding.dart';
import '../bindings/meal_binding.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HeroPage(),
      binding: HomeBinding(),
    ),
    // In your app's route table
    GetPage(
      name: '/scan-your-thali',
      page: () => ScanYourThaliPage(),
      binding: MealBinding(),
    ),
    GetPage(name: AppRoutes.thalAIGreetScreen,
        page: () => HeroPage(),
    ),
  ];
}
