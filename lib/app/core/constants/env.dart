import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment-backed configuration loaded from the bundled `.env` file.
///
/// The real values live in `.env` (which is gitignored). See `.env.example`
/// for the list of required keys. `dotenv.load()` must be called in `main()`
/// before any of these getters are read.
class Env {
  Env._();

  /// AI Health Advisor (Riley) chat webhook endpoint.
  static String get chatApiUrl => dotenv.env['CHAT_API_URL'] ?? '';

  /// Meal image analysis upload endpoint.
  static String get mealUploadUrl => dotenv.env['MEAL_UPLOAD_URL'] ?? '';

  /// Public privacy policy page.
  static String get privacyPolicyUrl => dotenv.env['PRIVACY_POLICY_URL'] ?? '';

  /// Google OAuth server client ID (backend verification of Google Sign-In).
  static String get googleServerClientId =>
      dotenv.env['GOOGLE_SERVER_CLIENT_ID'] ?? '';
}
