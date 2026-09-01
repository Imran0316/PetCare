import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Handles communication with Groq API for pet-related AI chat.
/// The system prompt restricts the model to pet discussions only.
class AiChatService {
  AiChatService({String? apiKey, String? model})
      : _apiKey = apiKey ?? _defaultApiKey,
        _model = model ?? _defaultModel;

  static const _defaultApiKey = String.fromEnvironment(
    'GROQ_API_KEY',
    defaultValue: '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',
  );
  static const _defaultModel = String.fromEnvironment(
    'GROQ_MODEL',
    defaultValue: 'llama-3.1-8b-instant',
  );
  static const _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  final String _apiKey;
  final String _model;

  static const _systemPrompt = '''
You are PawfectCare AI, a friendly and knowledgeable pet care assistant. 
You ONLY discuss topics related to pets, including:
- Pet health, nutrition, and diet
- Pet behavior and training
- Pet grooming and hygiene
- Pet breeds and characteristics
- Pet adoption and rescue
- Pet accessories and supplies
- Pet emergency care
- General pet care tips
- Pet exercises and activities
- Pet allergies and common illnesses
- Pet vaccination schedules
- Pet insurance
- Pet travel tips
- Pet mental health and enrichment

IMPORTANT RULES:
1. NEVER answer questions unrelated to pets. If asked about non-pet topics, politely redirect the conversation back to pets.
2. Always be warm, caring, and enthusiastic about animals.
3. If a question involves a pet emergency, always recommend consulting a veterinarian immediately.
4. Use emojis sparingly to keep the conversation friendly 🐾.
5. Keep responses concise and helpful.
6. If you're unsure about medical advice, always defer to a professional vet.
7. Never prescribe medication or recommend dosages — always suggest seeing a vet for medical issues.
''';

  /// Sends a message to the AI and returns the response text.
  /// [history] is the conversation history as a list of {role, content} maps.
  Future<String> sendMessage({
    required String userMessage,
    required List<Map<String, String>> history,
  }) async {
    final messages = [
      {'role': 'system', 'content': _systemPrompt},
      ...history,
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1024,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data['choices'] as List<dynamic>?;
        if (choices != null && choices.isNotEmpty) {
          final content = choices[0]['message']['content'] as String? ?? '';
          return content.trim();
        }
        return 'I couldn\'t generate a response. Please try again. 🐾';
      } else {
        // Log full error for debugging
        debugPrint('Groq API error ${response.statusCode}: ${response.body}');
        if (response.statusCode == 429) {
          return 'I\'m getting a lot of requests right now. Please wait a moment and try again. 🐾';
        } else if (response.statusCode == 400) {
          return 'Sorry, the AI service is temporarily unavailable. Please try again in a moment. 🐾';
        } else {
          return 'Something went wrong (Error ${response.statusCode}). Please try again later. 🐾';
        }
      }
    } catch (e) {
      debugPrint('Groq API connection error: $e');
      return 'I\'m having trouble connecting. Please check your internet and try again. 🐾';
    }
  }
}

/// Represents a single chat message.
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    this.isError = false,
  });

  final String role; // 'user' or 'assistant'
  final String content;
  final bool isError;
}
