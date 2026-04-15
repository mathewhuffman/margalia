import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_state.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_state.dart';
import 'package:margalia_app/src/features/books/presentation/widgets/book_cover_art.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookDetailCubit, BookDetailState>(
      builder: (context, detailState) {
        final book = detailState.book;

        return BlocBuilder<BookJourneyCubit, BookJourneyState>(
          builder: (context, journeyState) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  book?.title ?? 'Book',
                  style: AppTypography.brandMark.copyWith(fontSize: 28),
                ),
              ),
              bottomNavigationBar: book == null
                  ? null
                  : SafeArea(
                      minimum: const EdgeInsets.fromLTRB(
                        AppSpacing.screenH,
                        AppSpacing.sm,
                        AppSpacing.screenH,
                        AppSpacing.lg,
                      ),
                      child: journeyState.hasStarted
                          ? _ContinueJourneyBar(
                              journeyState: journeyState,
                              book: book,
                            )
                          : FilledButton.icon(
                              onPressed: journeyState.isStarting
                                  ? null
                                  : () => _showJourneyPreview(context, book),
                              icon: journeyState.isStarting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.auto_awesome_rounded),
                              label: Text(
                                journeyState.isStarting
                                    ? 'Starting journey'
                                    : 'Start journey',
                              ),
                            ),
                    ),
              body: _Body(state: detailState, bookId: bookId),
            );
          },
        );
      },
    );
  }

  Future<void> _showJourneyPreview(BuildContext context, BookDetail book) {
    final journeyCubit = context.read<BookJourneyCubit>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: journeyCubit,
        child: _JourneyPreviewSheet(book: book),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.bookId});

  final BookDetailState state;
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final book = state.book;
    final theme = Theme.of(context);

    if (state.viewStatus == ViewStatus.loading && book == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepSea),
      );
    }

    if (state.viewStatus == ViewStatus.failure && book == null) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 34,
                    color: AppColors.deepSea,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    state.message ?? 'We could not load this book.',
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton(
                    onPressed: () =>
                        context.read<BookDetailCubit>().loadBook(bookId),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (book == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.sm,
        AppSpacing.screenH,
        AppSpacing.xxxl,
      ),
      children: [
        _BookHero(book: book),
        const SizedBox(height: AppSpacing.xxl),
        _JourneySummaryCard(book: book),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About this book', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                Text(
                  book.description?.trim().isNotEmpty == true
                      ? book.description!
                      : 'This title is in your catalog now, but its fuller description has not arrived yet. You can still begin the journey and let chapter data catch up later.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSoft(0.74),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.hasChapters ? 'Chapter path' : 'Book-level node',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                if (book.chapters.isEmpty)
                  Text(
                    'No chapter map has been attached yet, so every reflection would connect to the book as a whole until chapter data is added.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSoft(0.72),
                      height: 1.55,
                    ),
                  )
                else
                  ...book.chapters.map(
                    (chapter) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDim,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.deepSeaSoft(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusSm,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${chapter.number}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.deepSea,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    chapter.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  if (chapter.pageStart != null ||
                                      chapter.pageEnd != null) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      _pageRangeLabel(
                                        chapter.pageStart,
                                        chapter.pageEnd,
                                      ),
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.inkSoft(0.6),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _pageRangeLabel(int? pageStart, int? pageEnd) {
    if (pageStart == null && pageEnd == null) {
      return 'Pages not listed yet';
    }

    if (pageStart != null && pageEnd != null) {
      return 'Pages $pageStart-$pageEnd';
    }

    return 'Page ${pageStart ?? pageEnd}';
  }
}

class _BookHero extends StatelessWidget {
  const _BookHero({required this.book});

  final BookDetail book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF5EEDF), Color(0xFFEADFD1), Color(0xFFE3E8E2)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;

          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _HeroPill(
                    label: book.hasChapters
                        ? 'Chapter journey'
                        : 'Single-node journey',
                    color: book.hasChapters ? AppColors.moss : AppColors.copper,
                  ),
                  if (book.publishedYear != null)
                    _HeroPill(
                      label: '${book.publishedYear}',
                      color: AppColors.deepSea,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                book.title,
                style: AppTypography.brandMark.copyWith(
                  fontSize: 42,
                  color: AppColors.deepSea,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                book.author,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.inkSoft(0.76),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                book.hasChapters
                    ? 'This story already has chapter nodes waiting for thoughts, highlights, and live reading moments.'
                    : 'This story will begin as a single reflective node until chapters are ingested later.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkSoft(0.72),
                  height: 1.6,
                ),
              ),
            ],
          );

          if (!isWide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: BookCoverArt(
                    title: book.title,
                    coverUrl: book.coverUrl,
                    width: 172,
                    height: 244,
                    borderRadius: AppSpacing.radiusLg,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                details,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCoverArt(
                title: book.title,
                coverUrl: book.coverUrl,
                width: 196,
                height: 280,
                borderRadius: AppSpacing.radiusLg,
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

class _JourneySummaryCard extends StatelessWidget {
  const _JourneySummaryCard({required this.book});

  final BookDetail book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Journey snapshot', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Text(
              book.journey.isChapterMode
                  ? 'Margalia will treat this book as a path of ${book.journey.nodes.length} chapter nodes.'
                  : 'Margalia will treat this book as one luminous book-level node until chapter data appears.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.inkSoft(0.72),
                height: 1.55,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: book.journey.nodes
                  .take(6)
                  .map(
                    (node) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepSeaSoft(0.08),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        node.subtitle == null
                            ? node.title
                            : '${node.subtitle} - ${node.title}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.deepSea,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueJourneyBar extends StatelessWidget {
  const _ContinueJourneyBar({required this.journeyState, required this.book});

  final BookJourneyState journeyState;
  final BookDetail book;

  @override
  Widget build(BuildContext context) {
    final progress = journeyState.userBook?.progress;
    final chapterLabel = progress?.currentChapter != null
        ? 'Chapter ${progress!.currentChapter!.number}: ${progress.currentChapter!.title}'
        : null;
    final route = '/book/${book.id}/journey';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (progress != null && progress.progressPercent > 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress.progressPercent / 100,
              backgroundColor: AppColors.deepSeaSoft(0.1),
              color: AppColors.moss,
              minHeight: 4,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (chapterLabel != null) ...[
          Text(
            chapterLabel,
            style: AppTypography.caption.copyWith(
              color: AppColors.inkSoft(0.72),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        FilledButton.icon(
          onPressed: () => context.push(route),
          icon: const Icon(Icons.auto_awesome_rounded),
          label: const Text('Open journey map'),
        ),
      ],
    );
  }
}

class _JourneyPreviewSheet extends StatelessWidget {
  const _JourneyPreviewSheet({required this.book});

  final BookDetail book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF18303A), Color(0xFF254955), Color(0xFF4F706A)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.lg,
            AppSpacing.screenH,
            AppSpacing.screenV,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Start journey',
                style: AppTypography.brandMark.copyWith(
                  fontSize: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                book.journey.isChapterMode
                    ? 'The calm shell falls away here. This book opens as a chapter path, ready for thoughts to gather around each stop.'
                    : 'This book does not have chapter data yet, so the journey begins as a single node where every reflection can still gather.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: ListView.separated(
                  itemCount: book.journey.nodes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final node = book.journey.nodes[index];
                    final isChapter = node.type == JourneyNodeType.chapter;

                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isChapter
                                  ? AppColors.copper.withValues(alpha: 0.24)
                                  : Colors.white.withValues(alpha: 0.14),
                            ),
                            child: Icon(
                              isChapter
                                  ? Icons.auto_awesome_rounded
                                  : Icons.circle_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  node.subtitle ?? 'Book-level node',
                                  style: AppTypography.caption.copyWith(
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  node.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (node.pageStart != null ||
                                    node.pageEnd != null ||
                                    (!isChapter && node.subtitle != null)) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    _nodeSupportingText(node),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.74,
                                      ),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.deepSea,
                  ),
                  onPressed: () async {
                    final journeyCubit = context.read<BookJourneyCubit>();
                    final router = GoRouter.of(context);
                    final navigator = Navigator.of(context);
                    final initialChapterId = book.chapters.isNotEmpty
                        ? book.chapters.first.id
                        : null;

                    await journeyCubit.startJourney(
                      book.id,
                      chapterId: initialChapterId,
                    );
                    if (!context.mounted || !journeyCubit.state.hasStarted) {
                      return;
                    }

                    navigator.pop();
                    router.push('/book/${book.id}/journey');
                  },
                  child: const Text('Begin this journey'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Step back to the book',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _nodeSupportingText(JourneyNode node) {
    if (node.pageStart != null && node.pageEnd != null) {
      return 'Pages ${node.pageStart}-${node.pageEnd}';
    }

    if (node.pageStart != null || node.pageEnd != null) {
      return 'Page ${node.pageStart ?? node.pageEnd}';
    }

    return 'This entry becomes the shared anchor for book-level reflections.';
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.color});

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
