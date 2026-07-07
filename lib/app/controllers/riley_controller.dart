import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/env.dart';
import '../models/user_profile_model.dart';
import '../services/profile_storage_service.dart';
import '../views/ai_consent/ai_consent_dialog.dart';

class RileyController extends GetxController {
  // Observable list of chat messages
  final messages = <ChatMessage>[].obs;

  // Loading state
  final isLoading = false.obs;

  // Text editing controller for input field
  final TextEditingController textController = TextEditingController();

  // Scroll controller for chat list
  final ScrollController scrollController = ScrollController();

  // Session ID (modifiable for future use)
  late String sessionId;

  // Dio instance
  late Dio _dio;

  // Profile storage service
  final ProfileStorageService _profileStorage = ProfileStorageService();

  // API endpoint (loaded from .env)
  static String get apiEndpoint => Env.chatApiUrl;

  @override
  void onInit() {
    super.onInit();

    // Initialize Dio with configuration
    _initializeDio();

    // Generate unique session ID
    sessionId = const Uuid().v4();

    // Add welcome message from Riley
    _addWelcomeMessage();
  }

  // Initialize Dio with base options
  void _initializeDio() {
    final baseOptions = BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
      validateStatus: (status) {
        // Accept all status codes to handle them manually
        return status != null && status < 500;
      },
    );

    _dio = Dio(baseOptions);

    // Add interceptors for logging (optional - useful for debugging)
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => debugPrint(obj.toString()),
      ),
    );
  }

  void _addWelcomeMessage() {
    messages.add(
      ChatMessage(
        text: "Hi there! 👋 I'm your AI Health Advisor. How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  // Send message to API using Dio.
  Future<void> sendMessage(String messageText) async {
    if (messageText.trim().isEmpty || isLoading.value) return;

    // === AI DATA-SHARING CONSENT (Apple Guideline 5.1.1) ===
    // Must run before any message or profile data leaves the device.
    final consented = await AiConsentDialog.ensureConsent(AiFeature.chatbot);
    if (!consented) return;
    // === END CONSENT ===

    // Show loading state immediately to prevent multiple taps
    isLoading.value = true;

    // Add user message to chat
    final userMessage = ChatMessage(
      text: messageText.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    messages.add(userMessage);

    // Clear input field
    textController.clear();

    // Scroll to bottom
    _scrollToBottom();

    try {
      // Get user profile from storage
      UserProfile? profile = _profileStorage.getProfile();

      // If profile not in storage, fetch from Firestore
      if (profile == null) {
        debugPrint('Profile not in storage, fetching from Firestore...');
        profile = await _profileStorage.fetchAndSaveProfile();
      }

      if (profile == null) {
        throw Exception('Unable to load user profile');
      }

      // Prepare request body
      final requestBody = {
        'sessionId': sessionId,
        'action': 'sendMessage',
        'chatInput': messageText.trim(),
        'userProfile': profile.toApiFormat(),
      };

      // Make API request using Dio
      final response = await _dio.post(
        apiEndpoint,
        data: requestBody,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final rileyResponse = data['output'] ?? 'Sorry, I didn\'t get a response.';

        // Add Riley's response to chat
        final aiMessage = ChatMessage(
          text: rileyResponse,
          isUser: false,
          timestamp: DateTime.now(),
        );
        messages.add(aiMessage);

        // Scroll to bottom
        _scrollToBottom();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to get response from AI Health Advisor',
        );
      }
    } on DioException catch (e) {
      // Handle Dio-specific errors
      String errorMessage = _handleDioError(e);
      _showErrorDialog(errorMessage, messageText);
    } catch (e) {
      // Handle any other errors
      debugPrint('Error: $e');
      _showErrorDialog('Oops! Something went wrong. Please try again.', messageText);
    } finally {
      isLoading.value = false;
    }
  }

  // Handle different Dio error types
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection and try again.';

      case DioExceptionType.badResponse:
        return 'Server error (${error.response?.statusCode}). Please try again later.';

      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network and try again.';

      case DioExceptionType.cancel:
        return 'Request was cancelled.';

      default:
        return 'Oops! Something went wrong. Please try again.';
    }
  }

  // Retry sending message
  void retryMessage(String messageText) {
    sendMessage(messageText);
  }

  // Show error dialog
  void _showErrorDialog(String errorMessage, String originalMessage) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(
              'Error',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          errorMessage,
          style: const TextStyle(color: Color(0xFFA0A0A0), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFFA0A0A0)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              retryMessage(originalMessage);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Scroll to bottom of chat
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}

// Chat Message Model
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
