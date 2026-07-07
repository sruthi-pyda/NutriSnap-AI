import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../core/constants/env.dart';
import '../models/meal_model.dart';

class ImageUploadService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 60),
  ));

  Future<MealOutput?> uploadImage(File imageFile) async {
    final String uploadUrl = Env.mealUploadUrl;

    try {
      String fileName = imageFile.path.split('/').last;

      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      Response response = await _dio.post(
        uploadUrl,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      debugPrint('🟢 Response status: ${response.statusCode}');
      debugPrint(const JsonEncoder.withIndent('  ').convert(response.data));
      debugPrint('🟢 Response headers: ${response.headers}');

      // Parse response JSON to your model
      if (response.statusCode == 200 && response.data != null) {
        return MealOutput.fromJson(response.data is List ? response.data.first : response.data);
      }

      // Non-200 status code
      throw ImageUploadException('Server returned status ${response.statusCode}');
    } on DioException catch (e) {
      debugPrint('❌ Upload error: $e');

      // Handle specific network errors
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ImageUploadException('Request timed out. Please check your internet connection and try again.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw ImageUploadException('Unable to connect to server. Please check your internet connection.');
      } else if (e.response?.statusCode != null && e.response!.statusCode! >= 500) {
        throw ImageUploadException('Server error occurred. Please try again later.');
      } else {
        throw ImageUploadException('Network error: ${e.message ?? 'Unknown error'}');
      }
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      throw ImageUploadException('An unexpected error occurred. Please try again.');
    }
  }
}

/// Custom exception for image upload errors
class ImageUploadException implements Exception {
  final String message;
  ImageUploadException(this.message);

  @override
  String toString() => message;
}
