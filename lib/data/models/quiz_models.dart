enum QuizQuestionType { mcq, trueFalse, matchDefinition, matchTerm, oddOneOut }

class QuizQuestion {
  const QuizQuestion({
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.relatedTermId,
  });

  final QuizQuestionType type;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String relatedTermId;
}

class QuizResult {
  const QuizResult({
    required this.date,
    required this.category,
    required this.score,
    required this.total,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
    date: DateTime.parse(json['date'] as String),
    category: json['category'] as String,
    score: json['score'] as int,
    total: json['total'] as int,
  );

  final DateTime date;
  final String category;
  final int score;
  final int total;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'category': category,
    'score': score,
    'total': total,
  };
}
