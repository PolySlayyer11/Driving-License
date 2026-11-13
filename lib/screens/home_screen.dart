import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'exam_screen.dart';
import 'study_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context),
          SliverToBoxAdapter(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220,
      collapsedHeight: 70,
      pinned: true,
      backgroundColor: AppTheme.navy,
      automaticallyImplyLeading: false,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final t = ((constraints.maxHeight - 70) / (220 - 70)).clamp(0.0, 1.0);
          return FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Deep navy base
                Container(color: AppTheme.navy),
                // Geometric accent shapes
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.navyMid.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                Positioned(
                  right: 40,
                  top: 30,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.gold.withValues(alpha: 0.15),
                    ),
                  ),
                ),
                Positioned(
                  left: -20,
                  bottom: -20,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.navyLight.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                // Content
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: Opacity(
                    opacity: t,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.gold,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'CAMBODIA · ប្រឡងបើកបរ',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.navy,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Driving\nLicense',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.0,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Study smart. Pass with confidence.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            title: Opacity(
              opacity: 1 - t,
              child: const Row(
                children: [
                  Icon(Icons.directions_car_rounded, color: AppTheme.gold, size: 22),
                  SizedBox(width: 10),
                  Text('Driving License', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildExamCard(context),
          const SizedBox(height: 28),
          _buildSectionTitle('ផ្នែកសិក្សា', 'Study Modules'),
          const SizedBox(height: 14),
          _buildStudyGrid(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String kh, String en) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppTheme.gold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(kh, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            Text(en, style: const TextStyle(fontSize: 11, color: AppTheme.textLight, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
          ],
        ),
      ],
    );
  }

  Widget _buildExamCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, _route(const ExamScreen())),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.navy, AppTheme.navyMid],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -30,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.gold.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.gold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.assignment_outlined, color: AppTheme.gold, size: 24),
                      ),
                      const SizedBox(width: 14),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ប្រឡងសាកល្បង', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                          Text('Practice Exam', style: TextStyle(fontSize: 12, color: AppTheme.gold, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Stats row
                  Row(
                    children: [
                      _examStat(Icons.help_outline_rounded, '45', 'Questions'),
                      _examStatDivider(),
                      _examStat(Icons.timer_outlined, '45', 'Minutes'),
                      _examStatDivider(),
                      _examStat(Icons.emoji_events_outlined, '38+', 'To Pass'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFB74D), size: 14),
                        const SizedBox(width: 6),
                        Text(
                          'Priority wrong = Auto-fail',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: AppTheme.gold,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('ចាប់ផ្តើមប្រឡង · Start Exam', style: TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.3)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, color: AppTheme.navy, size: 18),
                        ],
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

  Widget _examStat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppTheme.gold, size: 18),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.5), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _examStatDivider() {
    return Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1));
  }

  Widget _buildStudyGrid(BuildContext context) {
    final categories = [
      _Cat('general', 'ចំណេះដឹងទូទៅ', 'General', 'assets/icons/icon-general.png', AppTheme.catGeneral),
      _Cat('emergency', 'សង្គ្រោះបន្ទាន់', 'Emergency', 'assets/icons/icon-emergency.png', AppTheme.catEmergency),
      _Cat('technique', 'បច្ចេកទេសបើកបរ', 'Technique', 'assets/icons/icon-technique.png', AppTheme.catTechnique),
      _Cat('sign', 'ផ្លាកសញ្ញាចរាចរណ៍', 'Road Signs', 'assets/icons/icon-sign.png', AppTheme.catSign),
      _Cat('priority', 'សិទ្ធិអាទិភាព', 'Priority', 'assets/icons/icon-priority.png', AppTheme.catPriority),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.15,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) => _buildCategoryCard(context, categories[index]),
    );
  }

  Widget _buildCategoryCard(BuildContext context, _Cat cat) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        _route(StudyScreen(category: cat.id, title: '${cat.kh} (${cat.en})')),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: cat.color.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background accent
            Positioned(
              right: -10,
              bottom: -10,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cat.color.withValues(alpha: 0.07),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cat.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Image.asset(cat.icon, width: 28, height: 28),
                  ),
                  const Spacer(),
                  Text(
                    cat.kh,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary, height: 1.2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    cat.en,
                    style: TextStyle(fontSize: 10, color: cat.color, fontWeight: FontWeight.w600, letterSpacing: 0.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PageRoute _route(Widget screen) => MaterialPageRoute(builder: (_) => screen);
}

class _Cat {
  final String id, kh, en;
  final String icon;
  final Color color;
  const _Cat(this.id, this.kh, this.en, this.icon, this.color);
}
