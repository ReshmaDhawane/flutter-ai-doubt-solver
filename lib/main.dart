import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_config.dart';
import 'core/subjects.dart';
import 'data/repositories/chat_repository.dart';
import 'data/services/ai_service.dart';
import 'presentation/cubit/chat_cubit.dart';
import 'presentation/screens/chat_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final AiService ai = AppConfig.hasApiKey
      ? OpenAiCompatibleService(
          apiKey: AppConfig.apiKey,
          model: AppConfig.model,
          baseUrl: AppConfig.baseUrl,
        )
      : MockAiService();

  runApp(DoubtSolverApp(aiService: ai, repository: ChatRepository(prefs)));
}

class DoubtSolverApp extends StatelessWidget {
  const DoubtSolverApp({
    super.key,
    required this.aiService,
    required this.repository,
  });

  final AiService aiService;
  final ChatRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatCubit(aiService: aiService, repository: repository)
        ..loadSubject(Subject.general),
      child: MaterialApp(
        title: 'AI Doubt Solver',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const ChatScreen(),
      ),
    );
  }
}
