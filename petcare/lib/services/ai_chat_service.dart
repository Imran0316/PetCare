import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Handles communication with Groq API for pet-related AI chat.
/// The system prompt restricts the model to pet discussions only.
class AiChatService {
  AiChatService({String? apiKey, String? model})
      : _apiKey = apiKey ?? _resolveApiKey(),
        _model = model ?? _defaultModel;

  /// Reads GROQ_API_KEY from .env first, then falls back to the
  /// compile-time --dart-define value. No key is hardcoded in source.
  static String _resolveApiKey() {
    final fromDotEnv = dotenv.maybeGet('GROQ_API_KEY');
    if (fromDotEnv != null && fromDotEnv.isNotEmpty) {
      return fromDotEnv;
    }
    return const String.fromEnvironment('GROQ_API_KEY');
  }

  static const _defaultModel = String.fromEnvironment(
    'GROQ_MODEL',
    // llama-3.1-8b-instant was decommissioned on 2026-08-16; gpt-oss-20b is
    // the free-tier successor on Groq.
    defaultValue: 'openai/gpt-oss-20b',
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
    if (_apiKey.isEmpty) {
      return 'The AI chat isn\'t configured yet. Add your GROQ_API_KEY to the '
          '.env file (or run with --dart-define=GROQ_API_KEY=...) and restart. '
          'Get a free key at https://console.groq.com/keys 🐾';
    }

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
          if (content.trim().isNotEmpty) {
            return content.trim();
          }
          // Reasoning models (e.g. gpt-oss) can spend the whole token budget
          // on chain-of-thought and return empty content.
          return 'I couldn\'t generate a response. Please try again. 🐾';
        }
        return 'I couldn\'t generate a response. Please try again. 🐾';
      } else {
        // Log full error for debugging
        debugPrint('Groq API error ${response.statusCode}: ${response.body}');
        if (response.statusCode == 401) {
          // Show a masked hint of the key/model the app is actually sending so
          // a bad key in .env (or a stale build) is obvious from the bubble.
          final masked = _apiKey.length > 8
              ? '${_apiKey.substring(0, 6)}…${_apiKey.substring(_apiKey.length - 4)}'
              : '(empty)';
          return 'The AI service rejected the API key (Error 401). The app is '
              'sending key "$masked" with model "$_model". If that key does not '
              'match your GROQ_API_KEY in .env, close ALL tabs and re-run '
              'flutter. Get a free key at https://console.groq.com/keys 🐾';
        } else if (response.statusCode == 429) {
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
