import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_search_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_search_state.dart';
import 'package:margalia_app/src/features/books/presentation/widgets/book_list_card.dart';

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  static const _searchDebounceDuration = Duration(milliseconds: 1500);

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Library',
          style: AppTypography.brandMark.copyWith(fontSize: 28),
        ),
      ),
      body: BlocBuilder<BookSearchCubit, BookSearchState>(
        builder: (context, state) {
          final isFirstLoad =
              state.viewStatus == ViewStatus.loading && state.books.isEmpty;

          return RefreshIndicator(
            color: AppColors.deepSea,
            onRefresh: () => context.read<BookSearchCubit>().refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                AppSpacing.xxxl,
              ),
              children: [
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFF6EFE2),
                        Color(0xFFF2E6D4),
                        Color(0xFFE7ECE6),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Find the next story to travel through',
                        style: AppTypography.brandMark.copyWith(
                          fontSize: 36,
                          color: AppColors.deepSea,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Search for a title, author, or something you have been meaning to read. Margalia will tell you whether the journey is chapter-ready or still a single book-level path.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkSoft(0.74),
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _runSearchNow(context),
                        decoration: InputDecoration(
                          hintText: 'Search by title or author',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.trim().isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchDebounce?.cancel();
                                    _searchController.clear();
                                    setState(() {});
                                    context
                                        .read<BookSearchCubit>()
                                        .loadPopularBooks();
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                        onChanged: (_) => _handleSearchChanged(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.hasQuery
                                ? 'Results for "${state.query}"'
                                : 'Trending today',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            state.hasQuery
                                ? '${state.total} matches from the catalog and live metadata search'
                                : 'A calm shelf of titles readers are gravitating toward right now',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.inkSoft(0.7),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.hasQuery)
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          context.read<BookSearchCubit>().loadPopularBooks();
                        },
                        child: const Text('Show trending'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.message != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Text(
                      state.message!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                        height: 1.5,
                      ),
                    ),
                  ),
                if (isFirstLoad)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.huge),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.deepSea,
                      ),
                    ),
                  )
                else if (state.books.isEmpty)
                  _EmptyLibraryState(hasQuery: state.hasQuery)
                else
                  ...state.books.map(
                    (book) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: BookListCard(
                        book: book,
                        onTap: () => context.push('/book/${book.id}'),
                      ),
                    ),
                  ),
                if (state.hasMore) ...[
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: state.isLoadingMore
                          ? null
                          : () => context.read<BookSearchCubit>().loadMore(),
                      icon: state.isLoadingMore
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.expand_more_rounded),
                      label: Text(
                        state.isLoadingMore
                            ? 'Loading more'
                            : 'Load more books',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleSearchChanged(BuildContext context) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      if (!mounted) {
        return;
      }

      context.read<BookSearchCubit>().search(_searchController.text);
    });
  }

  void _runSearchNow(BuildContext context) {
    _searchDebounce?.cancel();
    FocusScope.of(context).unfocus();
    context.read<BookSearchCubit>().search(_searchController.text);
  }
}

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.deepSeaSoft(0.08),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: AppColors.deepSea,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              hasQuery
                  ? 'No books matched that search.'
                  : 'The shelf is quiet right now.',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              hasQuery
                  ? 'Try a different title, author, or a shorter search phrase.'
                  : 'Pull to refresh and see what rises to the top of the library.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.inkSoft(0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
