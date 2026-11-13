import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/question_model.dart';

class QuestionService {
  static final QuestionService _instance = QuestionService._internal();
  factory QuestionService() => _instance;
  QuestionService._internal();

  Future<List<Question>> loadQuestionsOfCategory(String category) async {
    try {
      final String path = 'assets/json/$category.json';
      final String response = await rootBundle.loadString(path);
      final List data = json.decode(response) as List;
      return data.map((q) => Question.fromJson(q, category)).toList();
    } catch (e) {
      debugPrint("Error loading category $category: $e");
      return [];
    }
  }

  Future<List<Question>> generateExamQuestions() async {
    final List<Question> allGeneral = await loadQuestionsOfCategory('general');
    final List<Question> allSign = await loadQuestionsOfCategory('sign');
    final List<Question> allPriority = await loadQuestionsOfCategory('priority');
    final List<Question> allTechnique = await loadQuestionsOfCategory('technique');
    final List<Question> allEmergency = await loadQuestionsOfCategory('emergency');

    allGeneral.shuffle();
    allSign.shuffle();
    allPriority.shuffle();
    allTechnique.shuffle();
    allEmergency.shuffle();

    final List<Question> examQuestions = [];

    // 15 General
    final int gen1End = allGeneral.length >= 15 ? 15 : allGeneral.length;
    examQuestions.addAll(allGeneral.sublist(0, gen1End));

    // 10 Sign
    final int signEnd = allSign.length >= 10 ? 10 : allSign.length;
    examQuestions.addAll(allSign.sublist(0, signEnd));

    // 5 Priority
    final int priorityEnd = allPriority.length >= 5 ? 5 : allPriority.length;
    examQuestions.addAll(allPriority.sublist(0, priorityEnd));

    // 5 General (non-overlapping)
    final int gen2Start = gen1End;
    final int gen2End = allGeneral.length >= gen2Start + 5 ? gen2Start + 5 : allGeneral.length;
    examQuestions.addAll(allGeneral.sublist(gen2Start, gen2End));

    // 5 Technical
    final int techEnd = allTechnique.length >= 5 ? 5 : allTechnique.length;
    examQuestions.addAll(allTechnique.sublist(0, techEnd));

    // 5 Emergency
    final int emergencyEnd = allEmergency.length >= 5 ? 5 : allEmergency.length;
    examQuestions.addAll(allEmergency.sublist(0, emergencyEnd));

    if (examQuestions.length < 45) {
      debugPrint('WARNING: Exam has only ${examQuestions.length}/45 questions. '
          'Some categories may not have enough data.');
    }

    return examQuestions;
  }
}