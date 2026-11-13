class Question {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final String category;

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.category,
  });

  factory Question.fromJson(Map<String, dynamic> json, String category) {
    final List<String> optionsList = [];
    int index = 0;
    while (json.containsKey(index.toString())) {
      optionsList.add(json[index.toString()] as String);
      index++;
    }

    final rawAnswer = json['answer'];
    int parsedCorrectIndex = 0;
    if (rawAnswer is int) {
      parsedCorrectIndex = rawAnswer;
    } else if (rawAnswer is String) {
      parsedCorrectIndex = int.tryParse(rawAnswer) ?? 0;
    }

    return Question(
      id: json['id']?.toString() ?? '',
      questionText: json['question'] as String? ?? '',
      options: optionsList,
      correctIndex: parsedCorrectIndex,
      category: category,
    );
  }
}