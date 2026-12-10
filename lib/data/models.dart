/// Data types for practice content.
class Word {
  const Word(this.w, this.real, this.lvl);
  final String w;
  final bool real;
  final int lvl;
  String get id => 'w-$w';
}

class Question {
  const Question(this.q, this.options, this.answer, this.why);
  final String q;
  final List<String> options;
  final int answer;
  final String why;
}

class Item {
  const Item({
    required this.id,
    required this.lvl,
    this.title,
    this.text,
    this.ja,
    this.scene,
    this.model,
    this.prompt,
    this.questions = const [],
  });
  final String id;
  final int lvl;
  final String? title;
  final String? text;
  final String? ja;
  final String? scene;
  final String? model;
  final String? prompt;
  final List<Question> questions;
}
