import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/question_service.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with TickerProviderStateMixin {
  List<Question>? _questions;
  bool _isLoading = true;
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};

  Timer? _timer;
  int _remainingTime = 45 * 60;

  late AnimationController _cardController;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _cardFade = CurvedAnimation(parent: _cardController, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final questions = await QuestionService().generateExamQuestions();
    setState(() {
      _questions = questions;
      _isLoading = false;
      _startTimer();
      _cardController.forward();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        setState(() => _remainingTime--);
      } else {
        _timer?.cancel();
        _navigateToResults(failedReason: 'timeout');
      }
    });
  }

  String _formatTime(int seconds) {
    final int m = seconds ~/ 60;
    final int s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  int _calculateScore() {
    if (_questions == null) return 0;
    int score = 0;
    for (int i = 0; i < _questions!.length; i++) {
      if (_selectedAnswers[i] == _questions![i].correctIndex) score++;
    }
    return score;
  }

  void _selectAnswer(int optionIndex) {
    if (_questions == null) return;
    setState(() => _selectedAnswers[_currentIndex] = optionIndex);
  }

  void _navigateToResults({String? failedReason}) {
    _timer?.cancel();

    // Check if any priority question was answered incorrectly or skipped, which is an auto-fail
    String? finalFailedReason = failedReason;
    if (finalFailedReason == null && _questions != null) {
      for (int i = 0; i < _questions!.length; i++) {
        final q = _questions![i];
        if (q.category == 'priority') {
          final userAns = _selectedAnswers[i];
          if (userAns == null || userAns != q.correctIndex) {
            finalFailedReason = 'priority';
            break;
          }
        }
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          questions: _questions ?? [],
          selectedAnswers: _selectedAnswers,
          score: _calculateScore(),
          failedReason: finalFailedReason,
        ),
      ),
    );
  }

  void _goNext() {
    if (_questions == null) return;

    final q = _questions![_currentIndex];
    if (q.category == 'priority') {
      final userAns = _selectedAnswers[_currentIndex];
      if (userAns != null && userAns != q.correctIndex) {
        _navigateToResults(failedReason: 'priority');
        return;
      }
    }

    if (_currentIndex < _questions!.length - 1) {
      _cardController.reset();
      setState(() => _currentIndex++);
      _cardController.forward();
    } else {
      _confirmFinish();
    }
  }

  void _confirmFinish() {
    final unanswered = _questions!.length - _selectedAnswers.length;
    if (unanswered > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('មានសំណួរមិនទាន់ឆ្លើយ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text('Unanswered Questions', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
            ],
          ),
          content: Text(
            'You have $unanswered unanswered question${unanswered > 1 ? "s" : ""}. '
            'Unanswered questions will be marked as wrong.\n\n'
            'អ្នកមានសំណួរ $unanswered មិនទាន់ឆ្លើយ។ សំណួរដែលមិនបានឆ្លើយនឹងត្រូវរាប់ជាខុស។',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('ត្រឡប់ · Go Back', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _navigateToResults();
              },
              style: FilledButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.navy),
              child: const Text('បញ្ចប់ · Finish', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
    } else {
      _navigateToResults();
    }
  }

  Future<bool> _showExitConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ចាកចេញពីការប្រឡង?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text('Leave Exam?', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
          ],
        ),
        content: const Text(
          'Your progress will be lost if you leave now.\n\n'
          'ប្រសិនបើអ្នកចាកចេញឥឡូវនេះ ការប្រឡងរបស់អ្នកនឹងត្រូវបាត់បង់។',
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('បន្ត · Stay', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('ចាកចេញ · Leave', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _goBack() {
    if (_currentIndex > 0) {
      _cardController.reset();
      setState(() => _currentIndex--);
      _cardController.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _questions == null) {
      return Scaffold(
        backgroundColor: AppTheme.navy,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.gold, strokeWidth: 2.5),
              const SizedBox(height: 20),
              Text(
                'Preparing your exam...',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              const Text('កំពុងរៀបចំសំណួរប្រឡង', style: TextStyle(color: AppTheme.gold, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    final q = _questions![_currentIndex];
    final isImage = q.category == 'sign' || q.category == 'priority';
    final isLast = _currentIndex == _questions!.length - 1;
    final isLowTime = _remainingTime < 300;
    final progress = (_currentIndex + 1) / _questions!.length;
    final catColor = AppTheme.categoryColor(q.category);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldLeave = await _showExitConfirmation();
        if (shouldLeave && mounted) {
          // ignore: use_build_context_synchronously
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
      backgroundColor: AppTheme.surface,
      body: Column(
        children: [
          // Top bar
          Container(
            color: AppTheme.navy,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      children: [
                        // Progress info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ប្រឡងសាកល្បង · Practice Exam',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Question ${_currentIndex + 1} of ${_questions!.length}',
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        // Timer
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isLowTime ? const Color(0xFFDC2626).withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isLowTime ? const Color(0xFFDC2626) : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: isLowTime ? const Color(0xFFFF6B6B) : AppTheme.gold,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _formatTime(_remainingTime),
                                style: TextStyle(
                                  color: isLowTime ? const Color(0xFFFF6B6B) : Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Progress bar
                  Stack(
                    children: [
                      Container(height: 3, color: Colors.white.withValues(alpha: 0.1)),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                        height: 3,
                        width: MediaQuery.of(context).size.width * progress,
                        decoration: BoxDecoration(
                          color: AppTheme.gold,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: FadeTransition(
                opacity: _cardFade,
                child: SlideTransition(
                  position: _cardSlide,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category pill
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: catColor.withValues(alpha: 0.25)),
                        ),
                        child: Text(
                          AppTheme.categoryLabel(q.category),
                          style: TextStyle(color: catColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.3),
                        ),
                      ),

                      // Question card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 3)),
                          ],
                        ),
                        child: isImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/sign/${q.questionText}',
                                  height: 170,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 170,
                                    color: AppTheme.surface,
                                    child: const Center(child: Icon(Icons.broken_image_outlined, color: AppTheme.textLight, size: 48)),
                                  ),
                                ),
                              )
                            : Text(
                                q.questionText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                  height: 1.55,
                                ),
                              ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'ជ្រើសរើសចម្លើយ · Choose your answer',
                        style: TextStyle(fontSize: 11, color: AppTheme.textLight, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                      ),
                      const SizedBox(height: 10),

                      // Options
                      ...q.options.asMap().entries.map((entry) {
                        final i = entry.key;
                        final text = entry.value;
                        final isSelected = _selectedAnswers[_currentIndex] == i;
                        return _buildOption(i, text, isSelected, catColor);
                      }),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom nav
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
            ),
            child: Row(
              children: [
                // Back
                _NavButton(
                  onTap: _currentIndex > 0 ? _goBack : null,
                  outlined: true,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 18),
                      SizedBox(width: 6),
                      Text('ថយក្រោយ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Next
                _NavButton(
                  onTap: _goNext,
                  outlined: false,
                  disabled: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLast ? 'បញ្ចប់ · Finish' : 'បន្ត · Next',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.navy),
                      ),
                      const SizedBox(width: 6),
                      Icon(isLast ? Icons.check_rounded : Icons.arrow_forward_rounded, size: 18, color: AppTheme.navy),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildOption(int index, String text, bool isSelected, Color catColor) {
    final letters = ['ក', 'ខ', 'គ', 'ឃ', 'ង'];
    final letter = index < letters.length ? letters[index] : '${index + 1}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectAnswer(index),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? catColor.withValues(alpha: 0.07) : AppTheme.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? catColor : const Color(0xFFE8ECF4),
                width: isSelected ? 2 : 1.5,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: catColor.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2))]
                  : [],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isSelected ? catColor : const Color(0xFFF0F4FF),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? catColor.withValues(alpha: 0.85) : AppTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
                if (isSelected)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Icon(Icons.check_circle_rounded, color: catColor, size: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Widget child;
  final bool outlined;
  final bool disabled;

  const _NavButton({required this.onTap, required this.child, required this.outlined, this.disabled = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: outlined
                ? Colors.transparent
                : (disabled ? const Color(0xFFE8ECF4) : AppTheme.gold),
            borderRadius: BorderRadius.circular(14),
            border: outlined
                ? Border.all(color: (onTap != null) ? const Color(0xFFCBD5E1) : const Color(0xFFE8ECF4), width: 1.5)
                : null,
          ),
          child: DefaultTextStyle(
            style: TextStyle(
              color: outlined
                  ? (onTap != null ? AppTheme.textSecondary : AppTheme.textLight)
                  : (disabled ? AppTheme.textLight : AppTheme.navy),
            ),
            child: IconTheme(
              data: IconThemeData(
                color: outlined
                    ? (onTap != null ? AppTheme.textSecondary : AppTheme.textLight)
                    : (disabled ? AppTheme.textLight : AppTheme.navy),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
