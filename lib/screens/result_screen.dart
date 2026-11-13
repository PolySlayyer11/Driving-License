import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'exam_screen.dart';

class ResultScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<int, int> selectedAnswers;
  final int score;
  final String? failedReason;

  const ResultScreen({
    super.key,
    required this.questions,
    required this.selectedAnswers,
    required this.score,
    required this.failedReason,
  });

  bool get isPassed => failedReason == null && score >= 38;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHero(context)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: Row(
                children: [
                  Container(width: 4, height: 20, decoration: BoxDecoration(color: AppTheme.gold, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ពិនិត្យឡើងវិញ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                      Text('Review Answers', style: TextStyle(fontSize: 11, color: AppTheme.textLight, letterSpacing: 0.4)),
                    ],
                  ),
                  const Spacer(),
                  Text('${questions.length} questions', style: const TextStyle(fontSize: 12, color: AppTheme.textLight, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildReviewCard(questions[index], index),
                childCount: questions.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final passColor = isPassed ? const Color(0xFF059669) : const Color(0xFFDC2626);
    final passBg = isPassed ? const Color(0xFFE8F8F2) : const Color(0xFFFFF0F0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.navy, isPassed ? const Color(0xFF064E3B) : const Color(0xFF7F1D1D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top nav
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  const Expanded(
                    child: Center(
                      child: Text('លទ្ធផលប្រឡង · Results', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Score circle
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
              builder: (context, value, child) => Transform.scale(scale: value, child: child),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CircularProgressIndicator(
                      value: score / 45,
                      strokeWidth: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(isPassed ? const Color(0xFF34D399) : const Color(0xFFFF6B6B)),
                    ),
                  ),
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white, height: 1),
                        ),
                        Text(
                          '/ 45',
                          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              decoration: BoxDecoration(
                color: passBg,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(isPassed ? Icons.check_circle_rounded : Icons.cancel_rounded, color: passColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    isPassed ? 'ជាប់ · PASSED' : 'ធ្លាក់ · FAILED',
                    style: TextStyle(color: passColor, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            _buildSubtext(),
            const SizedBox(height: 24),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Row(
                children: [
                  Expanded(
                    child: _ActionBtn(
                      label: 'ប្រឡងឡើងវិញ',
                      sublabel: 'Retake Exam',
                      icon: Icons.refresh_rounded,
                      bgColor: AppTheme.gold,
                      fgColor: AppTheme.navy,
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ExamScreen())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionBtn(
                      label: 'ត្រឡប់ទៅមេនូ',
                      sublabel: 'Go Home',
                      icon: Icons.home_rounded,
                      bgColor: Colors.white.withValues(alpha: 0.1),
                      fgColor: Colors.white,
                      onTap: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      ),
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

  Widget _buildSubtext() {
    String kh, en;
    Color color;

    if (failedReason == 'priority') {
      kh = 'ខុសសំណួរអាទិភាព — ធ្លាក់ស្វ័យប្រវត្ត';
      en = 'Priority question wrong — auto-fail';
      color = const Color(0xFFFF6B6B);
    } else if (failedReason == 'timeout') {
      kh = 'អស់ម៉ោងកំណត់';
      en = 'Time expired';
      color = const Color(0xFFFF6B6B);
    } else if (!isPassed) {
      final needed = 38 - score;
      kh = 'ខ្វះ $needed ពិន្ទុទៀតដើម្បីជាប់';
      en = 'Need $needed more point${needed > 1 ? "s" : ""} to pass (38/45)';
      color = const Color(0xFFFF6B6B);
    } else {
      kh = 'សូមអបអរសាទរ! អ្នកបានប្រឡងជាប់';
      en = 'Congratulations! You passed!';
      color = const Color(0xFF34D399);
    }

    return Column(
      children: [
        Text(kh, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 3),
        Text(en, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11), textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildReviewCard(Question q, int index) {
    final userAns = selectedAnswers[index];
    final isCorrect = userAns == q.correctIndex;
    final isImage = q.category == 'sign' || q.category == 'priority';
    final catColor = AppTheme.categoryColor(q.category);
    final letters = ['ក', 'ខ', 'គ', 'ឃ', 'ង'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(bottom: BorderSide(color: catColor.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: catColor, shape: BoxShape.circle),
                  child: Center(
                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(AppTheme.categoryLabel(q.category), style: TextStyle(color: catColor, fontSize: 11, fontWeight: FontWeight.w700)),
                const Spacer(),
                if (userAns == null)
                  _StatusChip(label: 'Skipped', color: AppTheme.textLight, bg: AppTheme.surface)
                else if (isCorrect)
                  const _StatusChip(label: 'Correct ✓', color: Color(0xFF059669), bg: Color(0xFFE8F8F2))
                else
                  const _StatusChip(label: 'Wrong ✗', color: Color(0xFFDC2626), bg: Color(0xFFFFF0F0)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                if (isImage)
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/sign/${q.questionText}',
                        height: 120,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: AppTheme.textLight, size: 40),
                      ),
                    ),
                  )
                else
                  Text(
                    q.questionText,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, height: 1.45),
                  ),

                const SizedBox(height: 12),

                ...q.options.asMap().entries.map((entry) {
                  final i = entry.key;
                  final text = entry.value;
                  final isCorrectOpt = i == q.correctIndex;
                  final isSelectedOpt = i == userAns;
                  final letter = i < letters.length ? letters[i] : '${i + 1}';

                  Color bg, borderColor, textColor;
                  Widget prefix;

                  if (isCorrectOpt) {
                    bg = const Color(0xFFE8F8F2);
                    borderColor = const Color(0xFF34D399);
                    textColor = const Color(0xFF065F46);
                    prefix = Container(
                      width: 22, height: 22,
                      decoration: const BoxDecoration(color: Color(0xFF059669), shape: BoxShape.circle),
                      child: const Center(child: Icon(Icons.check_rounded, color: Colors.white, size: 12)),
                    );
                  } else if (isSelectedOpt) {
                    bg = const Color(0xFFFFF0F0);
                    borderColor = const Color(0xFFF87171);
                    textColor = const Color(0xFF7F1D1D);
                    prefix = Container(
                      width: 22, height: 22,
                      decoration: const BoxDecoration(color: Color(0xFFDC2626), shape: BoxShape.circle),
                      child: const Center(child: Icon(Icons.close_rounded, color: Colors.white, size: 12)),
                    );
                  } else {
                    bg = const Color(0xFFF7F9FC);
                    borderColor = const Color(0xFFE8ECF4);
                    textColor = AppTheme.textSecondary;
                    prefix = Container(
                      width: 22, height: 22,
                      decoration: const BoxDecoration(color: Color(0xFFE8ECF4), shape: BoxShape.circle),
                      child: Center(child: Text(letter, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.textSecondary))),
                    );
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor, width: (isCorrectOpt || isSelectedOpt) ? 1.5 : 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        prefix,
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            text,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: (isCorrectOpt || isSelectedOpt) ? FontWeight.w700 : FontWeight.w500,
                              color: textColor,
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

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;
  const _StatusChip({required this.label, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label, sublabel;
  final IconData icon;
  final Color bgColor, fgColor;
  final VoidCallback onTap;

  const _ActionBtn({required this.label, required this.sublabel, required this.icon, required this.bgColor, required this.fgColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fgColor, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: fgColor, fontSize: 12, fontWeight: FontWeight.w800)),
                Text(sublabel, style: TextStyle(color: fgColor.withValues(alpha: 0.65), fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
