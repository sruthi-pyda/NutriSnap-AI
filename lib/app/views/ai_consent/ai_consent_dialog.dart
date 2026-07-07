import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/env.dart';
import '../../services/ai_consent_service.dart';

/// One-time disclosure + consent gate required before any personal data is sent
/// to the third-party AI service (Apple Guideline 5.1.1).
///
/// Usage:
/// ```dart
/// final allowed = await AiConsentDialog.ensureConsent(AiFeature.mealScan);
/// if (!allowed) return; // user declined — do NOT send data
/// ```
enum AiFeature { mealScan, chatbot }

class AiConsentDialog {
  static final AiConsentService _consent = AiConsentService();

  /// Returns true if data may be sent to the AI service. If the user has not
  /// previously consented, shows the disclosure and returns their choice.
  static Future<bool> ensureConsent(AiFeature feature) async {
    if (_consent.hasConsented) return true;

    final result = await Get.dialog<bool>(
      _AiConsentContent(feature: feature),
      barrierDismissible: false,
    );

    if (result == true) {
      await _consent.grantConsent();
      return true;
    }
    return false;
  }
}

class _AiConsentContent extends StatelessWidget {
  final AiFeature feature;
  const _AiConsentContent({required this.feature});

  static const _cardColor = Color(0xFF1A1A1A);
  static const _subText = Color(0xFFA0A0A0);

  Future<void> _launchPrivacyPolicy() async {
    final uri = Uri.parse(Env.privacyPolicyUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  String get _dataDescription {
    switch (feature) {
      case AiFeature.mealScan:
        return 'the photo of your meal';
      case AiFeature.chatbot:
        return 'your chat messages and profile details (such as age, gender, '
            'height, weight, activity level, dietary preferences and goals)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: _cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.privacy_tip_outlined, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI Data Sharing',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'To analyze your meals and answer your questions, THAL AI sends '
                '$_dataDescription to our third-party AI processing provider '
                '(OP Pollice Orit Solutions), which uses AI models to generate '
                'your results.',
                style: const TextStyle(color: _subText, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your data is sent securely and used only to provide this '
                'feature. We do not sell your personal data.',
                style: TextStyle(color: _subText, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _launchPrivacyPolicy,
                child: const Text(
                  'Read our Privacy Policy',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(result: false),
                      child: const Text(
                        'Not Now',
                        style: TextStyle(color: _subText),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Agree & Continue'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
