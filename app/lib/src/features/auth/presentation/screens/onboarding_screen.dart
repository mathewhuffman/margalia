import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/shared/widgets/reading_identity_picker.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  Set<String> _selectedIdentities = {};

  /// Total pages = 3 intro + 1 identity.
  static const _totalPages = 4;

  static const _introPages = [
    _IntroPage(
      title: 'Reading is a journey',
      body:
          'Every book unfolds chapter by chapter. '
          'Margalia lets you move through that journey and leave your mark along the way.',
      icon: Icons.auto_stories_rounded,
    ),
    _IntroPage(
      title: 'Share what you feel',
      body:
          'Capture highlights, reflections, and voice notes tied to the moment '
          'you experienced them — not as reviews, but as living thoughts.',
      icon: Icons.edit_note_rounded,
    ),
    _IntroPage(
      title: 'Read together',
      body:
          'Join book clubs and live reading rooms where friends travel through '
          'the same story in real time.',
      icon: Icons.people_outline_rounded,
    ),
  ];

  bool get _isLastPage => _page == _totalPages - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (!_isLastPage) {
      _controller.nextPage(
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
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _totalPages,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    if (i < _introPages.length) return _introPages[i];
                    return _IdentityPage(
                      selected: _selectedIdentities,
                      onChanged: (s) => setState(() => _selectedIdentities = s),
                    );
                  },
                ),
              ),

              // ── Dots ──
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_totalPages, (i) {
                    final active = i == _page;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.deepSea
                            : AppColors.deepSeaSoft(0.2),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // ── CTA ──
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  0,
                  AppSpacing.screenH,
                  AppSpacing.xxl,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(_isLastPage ? 'Get started' : 'Next'),
                  ),
                ),
              ),

              // ── Skip ──
              if (!_isLastPage)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(
                      'Skip',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkSoft(0.5),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Intro pages (pages 1–3)
// ─────────────────────────────────────────────────────────────────

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.deepSeaSoft(0.08),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Icon(icon, size: 40, color: AppColors.deepSea),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(
            title,
            style: AppTypography.brandMark.copyWith(fontSize: 32),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(body, style: AppTypography.tagline, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Page 4 — Reader identity
// ─────────────────────────────────────────────────────────────────

class _IdentityPage extends StatelessWidget {
  const _IdentityPage({required this.selected, required this.onChanged});

  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxxl),
          Text(
            'How do you read?',
            style: AppTypography.brandMark.copyWith(fontSize: 30),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Pick as many as feel right. There are no wrong answers — this '
            'just helps Margalia feel more like yours.',
            style: AppTypography.tagline.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.xxl),
          ReadingIdentityPicker(selected: selected, onChanged: onChanged),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'You can always change these later in your profile.',
            style: AppTypography.caption.copyWith(
              color: AppColors.inkSoft(0.45),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
        ],
      ),
    );
  }
}
