import '../datasources/ai_remote_data_source.dart';
import '../models/clothing_analysis_model.dart';
import '../models/outfit_critique_model.dart';
import '../models/stylist_chat_model.dart';

abstract interface class AiRepository {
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

final class DefaultAiRepository implements AiRepository {
  DefaultAiRepository(this._remoteDataSource);

  final AiRemoteDataSource _remoteDataSource;

  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) {
    return _remoteDataSource.analyzeClothing(
      filePath: filePath,
      filename: filename,
    );
  }

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) {
    return _remoteDataSource.chatWithStylist(
      message: message,
      history: history,
    );
  }

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) {
    return _remoteDataSource.critiqueOutfit(
      itemIds: itemIds,
      occasion: occasion,
      temperatureC: temperatureC,
    );
  }
}

