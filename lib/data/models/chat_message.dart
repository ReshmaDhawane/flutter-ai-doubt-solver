import 'package:equatable/equatable.dart';

enum Role { user, assistant }

enum MessageStatus { sent, failed }

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
    this.status = MessageStatus.sent,
  });

  final String id;
  final Role role;
  final String text;
  final DateTime createdAt;
  final MessageStatus status;

  bool get isUser => role == Role.user;

  ChatMessage copyWith({MessageStatus? status}) => ChatMessage(
        id: id,
        role: role,
        text: text,
        createdAt: createdAt,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        role: Role.values.byName(json['role'] as String),
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        status: MessageStatus.values.byName(json['status'] as String),
      );

  @override
  List<Object?> get props => [id, role, text, createdAt, status];
}
