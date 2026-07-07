import 'package:flutter/foundation.dart';

class FontManager {
  static String get primaryFont {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'SFPro';
      default:
        return 'Inter';
    }
  }
}
