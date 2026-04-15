import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_state.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/continue_reading_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/continue_reading_state.dart';
import 'package:margalia_app/src/features/books/presentation/widgets/book_cover_art.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Margalia',
          style: AppTypography.brandMark.copyWith(fontSize: 24),
        ),
        actions: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              final user = state.user;
              final avatarUrl = user?.avatarUrl;

              return IconButton(
                onPressed: () => context.push('/profile'),
                tooltip: 'Profile',
                icon: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.deepSeaSoft(0.14),
                  backgroundImage: avatarUrl != null
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: avatarUrl == null
                      ? Text(
                          _initials(user?.name),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.deepSea,
                                fontWeight: FontWeight.w700,
                              ),
                        )
                      : null,
                ),
              );
            },
          ),
          IconButton(
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout_rounded, size: 20),
            tooltip: 'Sign out',
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state.user;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.sm,
              AppSpacing.screenH,
              AppSpacing.xxxl,
            ),
            children: [
              // ── Welcome banner ──
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  gradient: AppColors.heroBannerGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,\n${user?.name ?? 'Reader'}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Pick up where you left off, or start something new.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: () => context.push('/books'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.deepSea,
                      ),
                      icon: const Icon(Icons.travel_explore_rounded, size: 18),
                      label: const Text('Find a book'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // ── Continue reading ──
              BlocBuilder<ContinueReadingCubit, ContinueReadingState>(
                builder: (context, readingState) {
                  if (readingState.viewStatus == ViewStatus.loading) {
                    return const SizedBox.shrink();
                  }

                  if (readingState.hasBooks) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Continue reading',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...readingState.books.map(
                          (userBook) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _ContinueReadingCard(
                              userBook: userBook,
                              onTap: () => context.push(
                                '/book/${userBook.book.id}/journey',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),

              // ── Section cards ──
              _HomeSection(
                onTap: () => context.push('/books'),
                icon: Icons.library_books_rounded,
                title: 'Start a new journey',
                description:
                    'Search the library, open a book, and step into its chapter path.',
              ),
              const SizedBox(height: AppSpacing.lg),
              const _HomeSection(
                icon: Icons.people_outline_rounded,
                title: 'Book clubs',
                description:
                    'See what your clubs are reading and join the conversation.',
              ),
              const SizedBox(height: AppSpacing.lg),
              const _HomeSection(
                icon: Icons.sensors_rounded,
                title: 'Live rooms',
                description:
                    'Read in real time with friends — thoughts stream as they happen.',
              ),
            ],
          );
        },
      ),
    );
  }

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'R';
    }

    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();

    return parts.map((part) => part[0].toUpperCase()).join();
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({required this.userBook, this.onTap});

  final UserBook userBook;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = userBook.progress;
    final chapterLabel = progress?.currentChapter != null
        ? 'Chapter ${progress!.currentChapter!.number}: ${progress.currentChapter!.title}'
        : null;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCoverArt(
                title: userBook.book.title,
                coverUrl: userBook.book.coverUrl,
                width: 56,
                height: 80,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userBook.book.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      userBook.book.author,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkSoft(0.7),
                      ),
                    ),
                    if (chapterLabel != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        chapterLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.deepSea,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (progress != null && progress.progressPercent > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progress.progressPercent / 100,
                          backgroundColor: AppColors.deepSeaSoft(0.1),
                          color: AppColors.moss,
                          minHeight: 4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${progress.progressPercent.round()}% complete',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.inkSoft(0.6),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.moss),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSection extends StatelessWidget {
  const _HomeSection({
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.deepSeaSoft(0.08),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, size: 22, color: AppColors.deepSea),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSoft(0.7),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.moss),
            ],
          ),
        ),
      ),
    );
  }
}
