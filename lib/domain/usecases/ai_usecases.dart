// lib/domain/usecases/ai_usecases.dart
import 'dart:async';
import '../../data/datasources/remote/openai_service.dart';
import '../../core/constants/api_constants.dart';

class AiUsecases {
  final OpenAIService _openAI;

  AiUsecases({OpenAIService? openAI}) : _openAI = openAI ?? OpenAIService();

  /// Returns a stream of AI response chunks
  Stream<String> getChatStream({
    required String message,
    required List<String> history,
  }) async* {
    final systemPrompt = ApiConstants.postpartumSystemPrompt;

    // Build messages list
    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...history.map((m) => {'role': 'user', 'content': m}),
      {'role': 'user', 'content': message},
    ];

    try {
      // Call OpenAI streaming API
      final stream = await _openAI.createChatCompletion(
        messages: messages,
        model: ApiConstants.openAiModel,
        stream: true,
      );

      // Yield each chunk as it arrives
      await for (final chunk in stream) {
        if (chunk.isNotEmpty) {
          yield chunk;
        }
      }
    } on Exception catch (e) {
      // Use Stream.error correctly
      yield* Stream.error('AI Error: ${e.toString()}');
    } catch (e) {
      yield* Stream.error('Unexpected error: ${e.toString()}');
    }
  }
}