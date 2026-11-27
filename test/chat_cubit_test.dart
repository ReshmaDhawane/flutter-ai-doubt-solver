import 'package:ai_doubt_solver/core/subjects.dart';
import 'package:ai_doubt_solver/data/models/chat_message.dart';
import 'package:ai_doubt_solver/data/repositories/chat_repository.dart';
import 'package:ai_doubt_solver/data/services/ai_service.dart';
import 'package:ai_doubt_solver/presentation/cubit/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAi extends Mock implements AiService {}

void main() {
  late _MockAi ai;
  late ChatRepository repo;

  setUpAll(() {
    registerFallbackValue(Subject.general);
    registerFallbackValue(<ChatMessage>[]);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = ChatRepository(await SharedPreferences.getInstance());
    ai = _MockAi();
  });

  test('send adds user + assistant messages and persists them', () async {
    when(() => ai.ask(subject: any(named: 'subject'), history: any(named: 'history')))
        .thenAnswer((_) async => '4');
    final cubit = ChatCubit(aiService: ai, repository: repo)
      ..loadSubject(Subject.maths);

    await cubit.send('2 + 2?');

    expect(cubit.state.messages.map((m) => m.text), ['2 + 2?', '4']);
    expect(cubit.state.isThinking, isFalse);
    expect(repo.load(Subject.maths).length, 2);
  });

  test('failure marks the question as failed and retry recovers', () async {
    when(() => ai.ask(subject: any(named: 'subject'), history: any(named: 'history')))
        .thenThrow(AiServiceException('Network error'));
    final cubit = ChatCubit(aiService: ai, repository: repo);

    await cubit.send('What is inertia?');
    expect(cubit.state.messages.single.status, MessageStatus.failed);
    expect(cubit.state.error, 'Network error');

    when(() => ai.ask(subject: any(named: 'subject'), history: any(named: 'history')))
        .thenAnswer((_) async => 'Resistance to change in motion.');
    await cubit.retry(cubit.state.messages.single);

    expect(cubit.state.messages.length, 2);
    expect(cubit.state.messages.first.status, MessageStatus.sent);
  });

  test('empty input is ignored', () async {
    final cubit = ChatCubit(aiService: ai, repository: repo);
    await cubit.send('   ');
    expect(cubit.state.messages, isEmpty);
    verifyNever(() => ai.ask(subject: any(named: 'subject'), history: any(named: 'history')));
  });
}
