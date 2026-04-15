import 'package:flutter/material.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';

class BookCoverArt extends StatelessWidget {
  const BookCoverArt({
    super.key,
    required this.title,
    this.coverUrl,
    this.width = 88,
    this.height = 128,
    this.borderRadius = AppSpacing.radiusMd,
  });

  final String title;
  final String? coverUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final imageUrl = coverUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.deepSeaSoft(0.18),
              AppColors.copper.withValues(alpha: 0.2),
            ],
          ),
        ),
        child: imageUrl == null || imageUrl.isEmpty
            ? _FallbackCover(title: title)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _FallbackCover(title: title),
              ),
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < 72 || constraints.maxHeight < 108;
        final padding = isCompact ? AppSpacing.md : AppSpacing.lg;
        final titleFontSize = isCompact ? 15.0 : 20.0;
        final titleLines = isCompact ? 3 : 4;
        final showFooter = !isCompact;

        return Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    title,
                    maxLines: titleLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.brandMark.copyWith(
                      fontSize: titleFontSize,
                      color: AppColors.deepSea,
                    ),
                  ),
                ),
              ),
              if (showFooter) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Margalia',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.deepSea,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
