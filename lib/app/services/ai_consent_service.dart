import 'package:get_storage/get_storage.dart';

/// Tracks the user's explicit consent to share personal data with the
/// third-party AI service that powers meal analysis and the Riley chatbot.
///
/// Apple Guideline 5.1.1(i)/(v): the app must disclose what data is sent,
/// identify the recipient, and obtain permission BEFORE transmitting any
/// personal data to a third-party AI service. This service persists that
/// permission so the disclosure is shown until the user agrees.
class AiConsentService {
  static final AiConsentService _instance = AiConsentService._internal();
  factory AiConsentService() => _instance;
  AiConsentService._internal();

  final GetStorage _storage = GetStorage();

  /// Storage key. Versioned so we can re-prompt if the disclosure materially
  /// changes (e.g. new data types or a new processor).
  static const String _consentKey = 'ai_data_sharing_consent_v1';

  /// Whether the user has agreed to share data with the AI service.
  bool get hasConsented => _storage.read<bool>(_consentKey) ?? false;

  /// Record the user's agreement.
  Future<void> grantConsent() async {
    await _storage.write(_consentKey, true);
  }

  /// Revoke consent (e.g. from a privacy setting in the profile screen).
  Future<void> revokeConsent() async {
    await _storage.write(_consentKey, false);
  }
}
