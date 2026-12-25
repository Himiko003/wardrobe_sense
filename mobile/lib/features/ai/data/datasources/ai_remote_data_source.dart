import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../models/clothing_analysis_model.dart';
import '../models/outfit_critique_model.dart';
import '../models/stylist_chat_model.dart';

abstract interface class AiRemoteDataSource {
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  });

  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  });

  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  });
}

final class DioAiRemoteDataSource implements AiRemoteDataSource {
  DioAiRemoteDataSource(
    this._dio, {
    Future<Uint8List> Function(String path)? readBytes,
  }) : _readBytes = readBytes ?? ((path) => XFile(path).readAsBytes());

  final Dio _dio;
  final Future<Uint8List> Function(String path) _readBytes;

  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) async {
    final effectiveName = (filename ?? filePath).toLowerCase();
    final contentType = effectiveName.endsWith('.png')
        ? DioMediaType('image', 'png')
        : effectiveName.endsWith('.webp')
            ? DioMediaType('image', 'webp')
            : DioMediaType('image', 'jpeg');

    final bytes = await _readBytes(filePath);
    final resolvedFilename = (filename != null && filename.trim().isNotEmpty)
        ? filename.trim()
        : (effectiveName.endsWith('.png')
            ? 'clothing_analysis.png'
            : effectiveName.endsWith('.webp')
                ? 'clothing_analysis.webp'
                : 'clothing_analysis.jpg');

    final multipartFile = MultipartFile.fromBytes(
      bytes,
      filename: resolvedFilename,
      contentType: contentType,
    );

    final formData = FormData.fromMap({
      'file': multipartFile,
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/analyze-clothing',
      data: formData,
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response from AI clothing analyzer.');
    }

    return ClothingAnalysisModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/stylist/chat',
      data: {
        'message': message,
        'history': history
            .map((item) => {
                  'role': item.role,
                  'text': item.text,
                })
            .toList(growable: false),
      },
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response from AI stylist chat.');
    }

    return StylistChatResponseModel.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/critique-outfit',
      data: {
        'itemIds': itemIds,
        'occasion': occasion,
        'temperatureC': temperatureC,
      },
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty response from AI outfit critique.');
    }

    return OutfitCritiqueModel.fromJson(Map<String, dynamic>.from(data));
  }
}

