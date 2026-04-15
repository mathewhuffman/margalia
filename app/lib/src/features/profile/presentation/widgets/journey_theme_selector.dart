import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/core/theme/journey_theme.dart';
import 'package:margalia_app/src/features/profile/presentation/cubit/journey_theme_cubit.dart';

class JourneyThemeSelector extends StatelessWidget {
  const JourneyThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JourneyThemeCubit, JourneyTheme>(
      builder: (context, active) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: JourneyTheme.all
                .map(
                  (theme) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: _ThemeCard(
                      theme: theme,
                      isSelected: theme.id == active.id,
                      onTap: () => context
                          .read<JourneyThemeCubit>()
                          .selectTheme(theme),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        );
      },
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  final JourneyTheme theme;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: 116,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          color: theme.swatchBackground,
          border: Border.all(
            color: isSelected
                ? theme.accent
                : Colors.white.withValues(alpha: 0.08),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.accent.withValues(alpha: 0.24),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 16,
                    child: _Swatch(
                      color: theme.swatchBackground,
                      size: 28,
                    ),
                  ),
                  _Swatch(color: theme.swatchSecondary, size: 28),
                  Positioned(
                    right: 16,
                    child: _Swatch(color: theme.swatchPrimary, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              theme.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: AppSpacing.xs),
              Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: theme.accent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
    );
  }
}
