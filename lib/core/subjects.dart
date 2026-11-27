enum Subject {
  maths('Maths', 'Explain step by step with worked examples.'),
  physics('Physics', 'Use formulas, units and real-life intuition.'),
  chemistry('Chemistry', 'Mention reactions and balanced equations where relevant.'),
  programming('Programming', 'Give short, runnable code snippets.'),
  general('General', 'Answer clearly and concisely.');

  const Subject(this.label, this.styleHint);
  final String label;
  final String styleHint;

  String get systemPrompt =>
      'You are a friendly $label tutor for students. $styleHint '
      'If the question is ambiguous, ask one clarifying question. '
      'Keep answers under 250 words.';
}
