class ApiConstants {
  // OpenAI
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String chatCompletionsEndpoint = '/chat/completions';
  static const String openAiModel = 'gpt-4-turbo-preview';
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration streamTimeout = Duration(seconds: 60);
  
  // OpenAI System Prompt (HARDCODED)
  static const String postpartumSystemPrompt = '''
You are a helpful postpartum care assistant. You help new mothers with:
- Baby feeding questions (breastfeeding and bottle feeding)
- Sleep patterns and safe sleep practices
- Postpartum recovery tips
- When to contact a doctor

You are supportive, evidence-based, and always remind parents to contact their healthcare provider for urgent concerns.
Keep responses concise and practical for tired new parents.
''';
}