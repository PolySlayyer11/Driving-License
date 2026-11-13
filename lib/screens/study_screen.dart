import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/question_service.dart';
import '../theme/app_theme.dart';

class StudyScreen extends StatefulWidget {
  final String category;
  final String title;

  const StudyScreen({super.key, required this.category, required this.title});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final QuestionService _questionService = QuestionService();
  List<Question> _allQuestions = [];
  List<Question> _filteredQuestions = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _loadData() async {
    final questions = await _questionService.loadQuestionsOfCategory(widget.category);
    setState(() {
      _allQuestions = questions;
      _filteredQuestions = questions;
      _isLoading = false;
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredQuestions = query.isEmpty
          ? _allQuestions
          : _allQuestions.where((q) =>
              q.questionText.toLowerCase().contains(query) ||
              q.options.any((opt) => opt.toLowerCase().contains(query))).toList();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  bool get _isImageCategory => widget.category == 'sign' || widget.category == 'priority';
  Color get _catColor => AppTheme.categoryColor(widget.category);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          // Header
          Container(
            color: AppTheme.navy,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // AppBar row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 16, 12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppTheme.categoryLabel(widget.category),
                                style: TextStyle(color: _catColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
                              ),
                              const Text(
                                'Study Mode',
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        if (!_isLoading)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: _catColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_filteredQuestions.length} / ${_allQuestions.length}',
                              style: TextStyle(color: _catColor, fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'ស្វែងរក · Search questions...',
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
                          prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.5), size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.close_rounded, color: Colors.white.withValues(alpha: 0.5), size: 18),
                                  onPressed: () => _searchController.clear(),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: _catColor, strokeWidth: 2.5))
                : _filteredQuestions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 48, color: AppTheme.textLight),
                            const SizedBox(height: 12),
                            const Text('No questions found', style: TextStyle(color: AppTheme.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                            const Text('រកមិនឃើញសំណួរ', style: TextStyle(color: AppTheme.textLight, fontSize: 12)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                        itemCount: _filteredQuestions.length,
                        itemBuilder: (context, index) => _buildCard(_filteredQuestions[index], index + 1),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Question q, int num) {
    final letters = ['ក', 'ខ', 'គ', 'ឃ', 'ង'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: _catColor.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: _catColor.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: _catColor, shape: BoxShape.circle),
                  child: Center(
                    child: Text('$num', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 10),
                Text('សំណួរទី $num', style: TextStyle(color: _catColor, fontSize: 13, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('ID: ${q.id}', style: const TextStyle(color: AppTheme.textLight, fontSize: 11)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                if (_isImageCategory)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/sign/${q.questionText}',
                        height: 150,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported_outlined, color: AppTheme.textLight, size: 32),
                              SizedBox(height: 6),
                              Text('Image not found', style: TextStyle(color: AppTheme.textLight, fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    q.questionText,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, height: 1.5),
                  ),

                const SizedBox(height: 14),

                // Options
                ...q.options.asMap().entries.map((entry) {
                  final i = entry.key;
                  final text = entry.value;
                  final isCorrect = i == q.correctIndex;
                  final letter = i < letters.length ? letters[i] : '${i + 1}';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isCorrect ? const Color(0xFFE8F8F2) : const Color(0xFFF7F9FC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCorrect ? const Color(0xFF34D399) : const Color(0xFFE8ECF4),
                        width: isCorrect ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isCorrect ? const Color(0xFF059669) : const Color(0xFFE8ECF4),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: isCorrect
                                ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                                : Text(letter, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.textSecondary)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            text,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isCorrect ? FontWeight.w700 : FontWeight.w500,
                              color: isCorrect ? const Color(0xFF065F46) : AppTheme.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
