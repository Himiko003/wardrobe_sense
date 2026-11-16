import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:wardrobe_sense/features/ai/data/models/clothing_analysis_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/outfit_critique_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/stylist_chat_model.dart';
import 'package:wardrobe_sense/features/ai/data/repositories/ai_repository.dart';
import 'package:wardrobe_sense/features/ai/presentation/providers/ai_providers.dart';

class FakeAiRemoteDataSource implements AiRemoteDataSource {
  bool shouldThrow = false;

  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) async {
    if (shouldThrow) throw Exception('Remote network failure');
    return const ClothingAnalysisModel(
      category: 'TOPS',
      subcategory: 'T-Shirt',
      name: 'Black Heavyweight Tee',
      primaryColor: 'Black',
      pattern: 'SOLID',
      material: 'Cotton',
      style: 'STREETWEAR',
      formality: 2,
      seasons: ['ALL_SEASON'],
      occasions: ['CASUAL'],
      confidence: 0.95,
      notes: 'Clean minimal fit',
    );
  }

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) async {
    if (shouldThrow) throw Exception('API connection timeout');
    return const StylistChatResponseModel(
      reply:
          'Pair your Black Heavyweight Tee with relaxed cargo pants and white leather sneakers.',
      suggestedItemIds: ['item-1', 'item-2'],
      referencedGaps: ['FOOTWEAR: smart loafers needed'],
    );
  }

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) async {
    if (shouldThrow) throw Exception('Critique service unavailable');
    return const OutfitCritiqueModel(
      overallScore: 88,
      critique: 'Balanced proportions with clean neutral color grounding.',
      strengths: ['Harmonious monochrome palette', 'Occasion-appropriate fit'],
      suggestions: ['Layer with an overshirt if temperature drops below 20C'],
    );
  }
}

void main() {
  group('DefaultAiRepository', () {
    late FakeAiRemoteDataSource fakeDataSource;
    late DefaultAiRepository repository;

    setUp(() {
      fakeDataSource = FakeAiRemoteDataSource();
      repository = DefaultAiRepository(fakeDataSource);
    });

    test('analyzeClothing returns parsed ClothingAnalysisModel', () async {
      final result = await repository.analyzeClothing(
        filePath: 'test/path/img.jpg',
        filename: 'img.jpg',
      );

      expect(result.name, 'Black Heavyweight Tee');
      expect(result.category, 'TOPS');
      expect(result.primaryColor, 'Black');
      expect(result.confidence, 0.95);
    });

    test('chatWithStylist returns StylistChatResponseModel', () async {
      final result = await repository.chatWithStylist(
        message: 'How should I style my tee?',
      );

      expect(result.reply, contains('Black Heavyweight Tee'));
      expect(result.suggestedItemIds, contains('item-1'));
      expect(result.referencedGaps, isNotEmpty);
    });

    test('critiqueOutfit returns OutfitCritiqueModel', () async {
      final result = await repository.critiqueOutfit(
        itemIds: ['item-1', 'item-2'],
        occasion: 'CASUAL',
        temperatureC: 22.0,
      );

      expect(result.overallScore, 88);
      expect(result.strengths.length, 2);
      expect(result.suggestions.length, 1);
    });
  });

  group('StylistChatNotifier', () {
    late FakeAiRemoteDataSource fakeDataSource;
    late ProviderContainer container;

    setUp(() {
      fakeDataSource = FakeAiRemoteDataSource();
      container = ProviderContainer(
        overrides: [
          aiRepositoryProvider.overrideWithValue(
            DefaultAiRepository(fakeDataSource),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state contains welcome message from assistant', () {
      final state = container.read(stylistChatNotifierProvider);

      expect(state.messages.length, 1);
      expect(state.messages.first.role, 'assistant');
      expect(state.messages.first.id, 'welcome');
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    test('sendMessage adds user message and replies with stylist advice',
        () async {
      final notifier = container.read(stylistChatNotifierProvider.notifier);

      await notifier.sendMessage('What should I wear today?');

      final state = container.read(stylistChatNotifierProvider);
      expect(state.messages.length, 3); // welcome, user, assistant
      expect(state.messages[1].role, 'user');
      expect(state.messages[1].text, 'What should I wear today?');
      expect(state.messages[2].role, 'assistant');
      expect(state.messages[2].text, contains('Black Heavyweight Tee'));
      expect(state.messages[2].suggestedItemIds, contains('item-1'));
      expect(state.isLoading, isFalse);
      expect(state.error, isNull);
    });

    test('sendMessage sets error on network failure without crashing',
        () async {
      fakeDataSource.shouldThrow = true;
      final notifier = container.read(stylistChatNotifierProvider.notifier);

      await notifier.sendMessage('Hello?');

      final state = container.read(stylistChatNotifierProvider);
      expect(state.isLoading, isFalse);
      expect(state.error, isNotNull);
      expect(state.messages.length, 2); // welcome + user message preserved
    });

    test('clearConversation resets back to single welcome message', () async {
      final notifier = container.read(stylistChatNotifierProvider.notifier);
      await notifier.sendMessage('Question 1');

      expect(container.read(stylistChatNotifierProvider).messages.length, 3);

      notifier.clearConversation();

      final state = container.read(stylistChatNotifierProvider);
      expect(state.messages.length, 1);
      expect(state.messages.first.role, 'assistant');
    });
  });
}

