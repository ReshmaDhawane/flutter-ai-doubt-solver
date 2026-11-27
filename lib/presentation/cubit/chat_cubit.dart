import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../core/subjects.dart';
import '../../data/models/chat_message.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/services/ai_service.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required AiService aiService,
    required ChatRepository repository,
    Uuid? uuid,
  })  : _ai = aiService,
        _repo = repository,
        _uuid = uuid ?? const Uuid(),
        super(const ChatState());

  final AiService _ai;
  final ChatRepository _repo;
  final Uuid _uuid;

  void loadSubject(Subject subject) {
    emit(ChatState(subject: subject, messages: _repo.load(subject)));
  }

  Future<void> send(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isThinking) return;

    final userMsg = ChatMessage(
      id: _uuid.v4(),
      role: Role.user,
      text: text,
      createdAt: DateTime.now(),
    );
    final withUser = [...state.messages, userMsg];
    emit(state.copyWith(messages: withUser, isThinking: true, clearError: true));
    await _askAi(withUser, userMsg);
  }

  /// Re-sends a failed question without duplicating it.
  Future<void> retry(ChatMessage failed) async {
    if (state.isThinking) return;
    final restored = state.messages
        .map((m) => m.id == failed.id ? m.copyWith(status: MessageStatus.sent) : m)
        .toList();
    emit(state.copyWith(messages: restored, isThinking: true, clearError: true));
    await _askAi(restored, failed);
  }

  Future<void> clear() async {
    await _repo.clear(state.subject);
    emit(ChatState(subject: state.subject));
  }

  Future<void> _askAi(List<ChatMessage> history, ChatMessage question) async {
    try {
      final answer = await _ai.ask(subject: state.subject, history: history);
      final updated = [
        ...history,
        ChatMessage(
          id: _uuid.v4(),
          role: Role.assistant,
          text: answer,
          createdAt: DateTime.now(),
        ),
      ];
      emit(state.copyWith(messages: updated, isThinking: false));
      await _repo.save(state.subject, updated);
    } on AiServiceException catch (e) {
      final marked = history
          .map((m) =>
              m.id == question.id ? m.copyWith(status: MessageStatus.failed) : m)
          .toList();
      emit(state.copyWith(messages: marked, isThinking: false, error: e.message));
      await _repo.save(state.subject, marked);
    }
  }
}
