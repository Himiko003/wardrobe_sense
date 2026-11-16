import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/ai_remote_data_source.dart';
import '../../data/models/outfit_critique_model.dart';
import '../../data/models/stylist_chat_model.dart';
import '../../data/repositories/ai_repository.dart';

final aiRemoteDataSourceProvider = Provider<AiRemoteDataSource>((ref) {
  final ApiClient apiClient = ref.watch(apiClientProvider);
  return DioAiRemoteDataSource(apiClient.dio);
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  final remote = ref.watch(aiRemoteDataSourceProvider);
  return DefaultAiRepository(remote);
});

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.suggestedItemIds = const <String>[],
    this.referencedGaps = const <String>[],
  });

  final String id;
  final String role; // 'user' or 'assistant'
  final String text;
  final DateTime timestamp;
  final List<String> suggestedItemIds;
  final List<String> referencedGaps;

  bool get isUser => role == 'user';
}

class StylistChatState {
  const StylistChatState({
    required this.messages,
    this.isLoading = false,
    this.error,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  StylistChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return StylistChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class StylistChatNotifier extends Notifier<StylistChatState> {
  static const _welcomeText =
      "Hello! I'm your AI Personal Stylist. I have complete access to your digitized wardrobe and style preferences.\n\nAsk me what to wear today, how to style a specific piece, or how to assemble looks for any occasion.";

  @override
  StylistChatState build() {
    return StylistChatState(
      messages: [
        ChatMessage(
          id: 'welcome',
          role: 'assistant',
          text: _welcomeText,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      text: trimmed,
      timestamp: DateTime.now(),
    );

    final updatedMessages = [...state.messages, userMessage];
    state = state.copyWith(
      messages: updatedMessages,
      isLoading: true,
      error: null,
    );

    try {
      final repository = ref.read(aiRepositoryProvider);

      // Build history for backend API (excluding welcome prompt)
      final history = updatedMessages
          .where((m) => !m.id.startsWith('welcome'))
          .map((m) => StylistMessageModel(
                role: m.isUser ? 'user' : 'model',
                text: m.text,
                timestamp: m.timestamp,
              ))
          .toList(growable: false);

      final response = await repository.chatWithStylist(
        message: trimmed,
        history: history.length > 1
            ? history.sublist(0, history.length - 1)
            : const <StylistMessageModel>[],
      );

      final assistantMessage = ChatMessage(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        role: 'assistant',
        text: response.reply,
        timestamp: DateTime.now(),
        suggestedItemIds: response.suggestedItemIds,
        referencedGaps: response.referencedGaps,
      );

      state = state.copyWith(
        messages: [...updatedMessages, assistantMessage],
        isLoading: false,
      );
    } catch (err) {
      state = state.copyWith(
        isLoading: false,
        error: 'Unable to reach Stylist. Please try again.',
      );
    }
  }

  void clearConversation() {
    state = StylistChatState(
      messages: [
        ChatMessage(
          id: 'welcome_${DateTime.now().millisecondsSinceEpoch}',
          role: 'assistant',
          text: _welcomeText,
          timestamp: DateTime.now(),
        ),
      ],
    );
  }
}

final stylistChatNotifierProvider =
    NotifierProvider<StylistChatNotifier, StylistChatState>(
  StylistChatNotifier.new,
);

@immutable
class OutfitCritiqueParams {
  const OutfitCritiqueParams({
    required this.itemIds,
    this.occasion = 'CASUAL',
    this.temperatureC = 25.0,
  });

  final List<String> itemIds;
  final String occasion;
  final double temperatureC;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OutfitCritiqueParams) return false;
    if (occasion != other.occasion || temperatureC != other.temperatureC) {
      return false;
    }
    if (itemIds.length != other.itemIds.length) return false;
    for (var i = 0; i < itemIds.length; i++) {
      if (itemIds[i] != other.itemIds[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(itemIds),
        occasion,
        temperatureC,
      );
}

/// Provider for ad-hoc outfit critique
final outfitCritiqueProvider = FutureProvider.family<
    OutfitCritiqueModel,
    OutfitCritiqueParams>(
  (ref, params) async {
    final repository = ref.watch(aiRepositoryProvider);
    return repository.critiqueOutfit(
      itemIds: params.itemIds,
      occasion: params.occasion,
      temperatureC: params.temperatureC,
    );
  },
);

