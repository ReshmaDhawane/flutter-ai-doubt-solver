import 'package:equatable/equatable.dart';

import '../../core/subjects.dart';
import '../../data/models/chat_message.dart';

class ChatState extends Equatable {
  const ChatState({
    this.subject = Subject.general,
    this.messages = const [],
    this.isThinking = false,
    this.error,
  });

  final Subject subject;
  final List<ChatMessage> messages;
  final bool isThinking;
  final String? error;

  ChatState copyWith({
    Subject? subject,
    List<ChatMessage>? messages,
    bool? isThinking,
    String? error,
    bool clearError = false,
  }) =>
      ChatState(
        subject: subject ?? this.subject,
        messages: messages ?? this.messages,
        isThinking: isThinking ?? this.isThinking,
        error: clearError ? null : error ?? this.error,
      );

  @override
  List<Object?> get props => [subject, messages, isThinking, error];
}
