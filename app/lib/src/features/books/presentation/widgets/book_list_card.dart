import 'package:flutter/material.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';
import 'package:margalia_app/src/features/books/presentation/widgets/book_cover_art.dart';

class BookListCard extends StatelessWidget {
  const BookListCard({super.key, required this.book, this.onTap});

  final BookSummary book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCoverArt(title: book.title, coverUrl: book.coverUrl),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _SignalPill(
                          label: book.hasChapters
                              ? 'Chapter-ready'
                              : 'Book-level journey',
                          color: book.hasChapters
                              ? AppColors.moss
                              : AppColors.copper,
                        ),
                        if (book.publishedYear != null)
                          _SignalPill(
                            label: '${book.publishedYear}',
                            color: AppColors.deepSea,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      book.title,
                      style: AppTypography.brandMark.copyWith(
                        fontSize: 30,
                        color: AppColors.deepSea,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      book.author,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.inkSoft(0.78),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      book.hasChapters
                          ? 'This title is ready to unfold chapter by chapter.'
                          : 'No chapter map yet, so the journey opens as a single reflective node.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSoft(0.72),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded, color: AppColors.moss),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignalPill extends StatelessWidget {
  const _SignalPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(label, style: AppTypography.caption.copyWith(color: color)),
    );
  }
}
