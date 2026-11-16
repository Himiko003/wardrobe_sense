import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/features/ai/data/datasources/ai_remote_data_source.dart';
import 'package:wardrobe_sense/features/ai/data/models/clothing_analysis_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/outfit_critique_model.dart';
import 'package:wardrobe_sense/features/ai/data/models/stylist_chat_model.dart';
import 'package:wardrobe_sense/features/ai/data/repositories/ai_repository.dart';
import 'package:wardrobe_sense/features/ai/presentation/providers/ai_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/screens/stylist_chat_screen.dart';

class FakeAiRemoteDataSource implements AiRemoteDataSource {
  @override
  Future<ClothingAnalysisModel> analyzeClothing({
    required String filePath,
    String? filename,
  }) async {
    return const ClothingAnalysisModel(
      category: 'TOPS',
      subcategory: 'T-Shirt',
      name: 'Black Heavyweight Tee',
      primaryColor: 'Black',
      pattern: 'SOLID',
      material: 'Cotton',
      style: 'STREETWEAR',
      formality: 2,
      confidence: 0.95,
      notes: 'Clean minimal fit',
    );
  }

  @override
  Future<StylistChatResponseModel> chatWithStylist({
    required String message,
    List<StylistMessageModel> history = const [],
  }) async {
    return const StylistChatResponseModel(
      reply: 'I recommend pairing your Black Tee with tailored trousers.',
      suggestedItemIds: ['item-1'],
      referencedGaps: ['FOOTWEAR: loafers needed'],
    );
  }

  @override
  Future<OutfitCritiqueModel> critiqueOutfit({
    required List<String> itemIds,
    String occasion = 'CASUAL',
    double temperatureC = 25.0,
  }) async {
    return const OutfitCritiqueModel(
      overallScore: 90,
      critique: 'Very clean silhouette and high cohesion.',
      strengths: ['Monochrome harmony'],
      suggestions: ['Add a watch'],
    );
  }
}

void main() {
  testWidgets('StylistChatScreen renders header, welcome bubble, and quick chips',
      (tester) async {
    final fakeDataSource = FakeAiRemoteDataSource();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiRepositoryProvider.overrideWithValue(
            DefaultAiRepository(fakeDataSource),
          ),
        ],
        child: const MaterialApp(
          home: StylistChatScreen(),
        ),
      ),
    );

    // Verify AppBar
    expect(find.text('AI PERSONAL STYLIST'), findsOneWidget);
    expect(find.text('Styling Consultation'), findsOneWidget);

    // Verify welcome message
    expect(find.textContaining("I'm your AI Personal Stylist"), findsOneWidget);

    // Verify quick prompt chips
    expect(
      find.text('What should I wear today for a casual look?'),
      findsOneWidget,
    );

    // Verify input field and send button
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
  });

  testWidgets(
      'Typing a question and sending adds user message and displays stylist response',
      (tester) async {
    final fakeDataSource = FakeAiRemoteDataSource();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiRepositoryProvider.overrideWithValue(
            DefaultAiRepository(fakeDataSource),
          ),
        ],
        child: const MaterialApp(
          home: StylistChatScreen(),
        ),
      ),
    );

    // Enter message
    await tester.enterText(find.byType(TextField), 'How do I style black cargo pants?');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pump();

    // Verify user message is visible
    expect(find.text('How do I style black cargo pants?'), findsOneWidget);

    // Complete async response
    await tester.pumpAndSettle();

    // Verify stylist reply is visible
    expect(
      find.text('I recommend pairing your Black Tee with tailored trousers.'),
      findsOneWidget,
    );

    // Verify gap tag is visible
    expect(find.text('FOOTWEAR: loafers needed'), findsOneWidget);
  });
}

