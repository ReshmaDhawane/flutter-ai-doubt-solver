import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/subjects.dart';
import '../models/chat_message.dart';

/// Persists one conversation per subject so history survives app restarts.
class ChatRepository {
  ChatRepository(this._prefs);
  final SharedPreferences _prefs;

  String _key(Subject s) => 'chat_history_${s.name}';

  List<ChatMessage> load(Subject subject) {
    final raw = _prefs.getString(_key(subject));
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> save(Subject subject, List<ChatMessage> messages) =>
      _prefs.setString(
        _key(subject),
        jsonEncode(messages.map((m) => m.toJson()).toList()),
      );

  Future<void> clear(Subject subject) => _prefs.remove(_key(subject));
}
