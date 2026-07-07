import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:thalai/app/bindings/login_binding.dart';
import 'package:thalai/app/services/connectivity_service.dart';
import 'package:thalai/app/services/google_auth_wrapper.dart';
import 'package:thalai/app/views/offline/no_internet_screen.dart';
import 'package:thalai/firebase_options.dart';
import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await GetStorage.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize connectivity monitoring
  Get.put(ConnectivityService());

  runApp(const ThalAIApp());

  // Lock orientation to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}

class ThalAIApp extends StatelessWidget {
  const ThalAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivityService = Get.find<ConnectivityService>();

    return GetMaterialApp(
      title: 'THAL AI',
      debugShowCheckedModeBanner: false,
      theme: appMaterialTheme,
      home: Obx(() => connectivityService.isConnected.value
          ? GoogleAuthWrapper()
          : const NoInternetScreen()),
      initialBinding: BindingsBuilder(() {
        LoginBinding().dependencies();
      }),
      getPages: AppPages.pages, // All routes defined here
    );
  }
}
