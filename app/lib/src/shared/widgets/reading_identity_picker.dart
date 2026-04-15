import 'package:flutter/material.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';

/// A warm, non-pressuring reading personality picker.
///
/// Design rule: no right or wrong answers — every option is presented
/// as equally valid. No competitive framing ("power reader", "speed
/// reader"). Labels feel like gentle self-descriptions, not rankings.
class ReadingIdentityPicker extends StatelessWidget {
  const ReadingIdentityPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  static const identities = [
    ReadingIdentity(
      key: 'slow',
      label: 'Slow & savoring',
      description: 'You linger on passages and let them settle.',
      icon: Icons.local_cafe_rounded,
    ),
    ReadingIdentity(
      key: 'deep_diver',
      label: 'Deep diver',
      description: 'You love losing yourself in long, layered stories.',
      icon: Icons.scuba_diving_rounded,
    ),
    ReadingIdentity(
      key: 'many_at_once',
      label: 'Many books at once',
      description: 'You keep a few going and move between them.',
      icon: Icons.library_books_rounded,
    ),
    ReadingIdentity(
      key: 'social',
      label: 'Better together',
      description: 'You like knowing friends are reading the same thing.',
      icon: Icons.people_outline_rounded,
    ),
    ReadingIdentity(
      key: 'reflective',
      label: 'Reflective',
      description: 'You think about what you read long after you close it.',
      icon: Icons.nights_stay_rounded,
    ),
    ReadingIdentity(
      key: 'curious',
      label: 'Curious explorer',
      description: 'You pick up books from every genre and tradition.',
      icon: Icons.explore_rounded,
    ),
  ];

  void _toggle(String key) {
    final next = Set<String>.of(selected);
    if (next.contains(key)) {
      next.remove(key);
    } else {
      next.add(key);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: identities.map((id) {
        final isSelected = selected.contains(id.key);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: _IdentityChip(
            identity: id,
            isSelected: isSelected,
            onTap: () => _toggle(id.key),
          ),
        );
      }).toList(),
    );
  }
}

class ReadingIdentity {
  const ReadingIdentity({
    required this.key,
    required this.label,
    required this.description,
    required this.icon,
  });

  final String key;
  final String label;
  final String description;
  final IconData icon;
}

class _IdentityChip extends StatelessWidget {
  const _IdentityChip({
    required this.identity,
    required this.isSelected,
    required this.onTap,
  });

  final ReadingIdentity identity;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepSeaSoft(0.1)
              : AppColors.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isSelected
                ? AppColors.deepSea.withValues(alpha: 0.35)
                : AppColors.deepSeaSoft(0.08),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              identity.icon,
              size: 22,
              color: isSelected ? AppColors.deepSea : AppColors.inkSoft(0.4),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    identity.label,
                    style: AppTypography.caption.copyWith(
                      color: isSelected ? AppColors.deepSea : AppColors.ink,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    identity.description,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkSoft(0.55),
                      fontWeight: FontWeight.w400,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: isSelected ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: AppColors.deepSea,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
