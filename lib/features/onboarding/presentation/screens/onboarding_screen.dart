import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

class _OnboardPage {
  final String emoji;
  final String title;
  final String subtitle;
  final Color bg;
  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.bg,
  });
}

const _pages = [
  _OnboardPage(
    emoji: '✦',
    title: 'Verified\nProfessionals Only',
    subtitle: 'LinkedIn-verified profiles so you always know who you\'re talking to. No anonymity, no guesswork.',
    bg: Color(0xFFF0EDE8),
  ),
  _OnboardPage(
    emoji: '◈',
    title: '5 Curated\nMatches Daily',
    subtitle: 'Our AI selects five people for you each day — based on career, values, and personality fit. Quality over quantity.',
    bg: Color(0xFFEBF0ED),
  ),
  _OnboardPage(
    emoji: '❋',
    title: 'Real\nConversations',
    subtitle: 'No swiping, no ghosting culture. TrustMatch is built for people serious about finding someone meaningful.',
    bg: Color(0xFFF0EBEB),
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_current < _pages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageCtrl,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (_, i) => _PageView(page: _pages[i]),
          ),
          // Bottom controls
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                28, 24, 28, MediaQuery.of(context).padding.bottom + 32,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _pages[_current].bg.withOpacity(0),
                    _pages[_current].bg,
                  ],
                ),
              ),
              child: Column(
                children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (i) {
                      final active = i == _current;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _next,
                    child: Text(
                      _current == _pages.length - 1
                          ? 'Get Started'
                          : 'Continue',
                    ),
                  ),
                  if (_current < _pages.length - 1) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        'Skip',
                        style: GoogleFonts.dmSans(
                          color: AppColors.textSecond,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  final _OnboardPage page;
  const _PageView({required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: page.bg,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 80),
          // Decorative symbol
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                page.emoji,
                style: const TextStyle(
                  fontSize: 28, color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Text(
            page.title,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 44, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, height: 1.1,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 40, height: 2,
            color: AppColors.accent,
          ),
          const SizedBox(height: 20),
          Text(
            page.subtitle,
            style: GoogleFonts.dmSans(
              fontSize: 16, color: AppColors.textSecond,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
