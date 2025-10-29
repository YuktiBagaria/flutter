// lib/data/datasources/remote/openai_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  final String apiKey = 'YOUR_API_KEY'; // Use secure storage in production
  final String baseUrl = 'https://api.openai.com/v1';

  Future<Stream<String>> createChatCompletion({
    required List<Map<String, String>> messages,
    required String model,
    bool stream = false,
  }) async {
    final uri = Uri.parse('$baseUrl/chat/completions');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages,
        'stream': stream,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenAI API error: ${response.body}');
    }

    if (!stream) {
      final data = jsonDecode(response.body);
      return Stream.value(data['choices'][0]['message']['content'] as String);
    }

    // Convert Uint8List → Stream<Uint8List> → then transform
    return Stream.fromIterable([response.bodyBytes])
        .transform(utf8.decoder)                    // Uint8List → String
        .transform(const LineSplitter())            // String → lines
        .where((line) => line.startsWith('data: ')) // filter
        .map((line) => line.substring(6))           // remove "data: "
        .where((data) => data != '[DONE]')          // skip end
        .map((data) {
          try {
            final json = jsonDecode(data);
            return json['choices'][0]['delta']['content'] as String? ?? '';
          } catch (_) {
            return '';
          }
        });
  }
}