import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final RxBool isConnected = true.obs;
  final RxBool isChecking = false.obs;
  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  @override
  void onInit() {
    super.onInit();
    _checkConnectivity();
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      _checkConnectivity();
    });
  }

  Future<void> _checkConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.contains(ConnectivityResult.none)) {
        isConnected.value = false;
        return;
      }
      // Verify actual internet reachability
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      isConnected.value = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      isConnected.value = false;
    } on TimeoutException catch (_) {
      isConnected.value = false;
    } catch (_) {
      isConnected.value = false;
    }
  }

  Future<void> retry() async {
    isChecking.value = true;
    await _checkConnectivity();
    isChecking.value = false;
  }

  @override
  void onClose() {
    _subscription.cancel();
    super.onClose();
  }
}
