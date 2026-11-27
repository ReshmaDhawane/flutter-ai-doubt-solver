import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/subjects.dart';
import '../models/chat_message.dart';

class AiServiceException implements Exception {
  AiServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Abstraction so the UI/business layer never depends on a concrete provider.
abstract class AiService {
  Future<String> ask({
    required Subject subject,
    required List<ChatMessage> history,
  });
}

/// Works with any OpenAI-compatible Chat Completions endpoint.
class OpenAiCompatibleService implements AiService {
  OpenAiCompatibleService({
    required this.apiKey,
    required this.model,
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final String model;
  final String baseUrl;
  final http.Client _client;

  static const _maxContextMessages = 12;

  @override
  Future<String> ask({
    required Subject subject,
    required List<ChatMessage> history,
  }) async {
    final recent = history.length > _maxContextMessages
        ? history.sublist(history.length - _maxContextMessages)
        : history;

    final body = jsonEncode({
      'model': model,
      'temperature': 0.3,
      'messages': [
        {'role': 'system', 'content': subject.systemPrompt},
        for (final m in recent)
          {'role': m.isUser ? 'user' : 'assistant', 'content': m.text},
      ],
    });

    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$baseUrl/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 30));
    } on Exception {
      throw AiServiceException('Network error. Check your connection.');
    }

    if (res.statusCode == 401) {
      throw AiServiceException('Invalid API key.');
    }
    if (res.statusCode == 429) {
      throw AiServiceException('Rate limited. Please try again shortly.');
    }
    if (res.statusCode >= 400) {
      throw AiServiceException('Server error (${res.statusCode}).');
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>;
    final content =
        (choices.first as Map<String, dynamic>)['message']['content'] as String;
    return content.trim();
  }
}

/// Offline tutor used when no API key is configured (demo / tests).
class MockAiService implements AiService {
  @override
  Future<String> ask({
    required Subject subject,
    required List<ChatMessage> history,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final question = history.lastWhere((m) => m.isUser).text;
    return '(${subject.label} demo tutor) Great question: "$question".\n\n'
        '1. Identify what is given and what is asked.\n'
        '2. Recall the core concept or formula.\n'
        '3. Apply it step by step and check units.\n\n'
        'Add an API key with --dart-define=AI_API_KEY=... for real answers.';
  }
}
