import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';
import 'package:margalia_app/src/features/books/models/book_journey.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_detail_state.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_cubit.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_state.dart';
import 'package:margalia_app/src/features/books/presentation/widgets/book_cover_art.dart';
import 'package:margalia_app/src/core/theme/journey_theme.dart';
import 'package:margalia_app/src/features/profile/presentation/cubit/journey_theme_cubit.dart';

class BookJourneyScreen extends StatelessWidget {
  const BookJourneyScreen({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return BlocBuilder<BookDetailCubit, BookDetailState>(
      builder: (context, detailState) {
        final book = detailState.book;

        if (detailState.viewStatus == ViewStatus.loading && book == null) {
          return Scaffold(
            backgroundColor: jt.backgroundGradient.first,
            body: Center(
              child: CircularProgressIndicator(color: jt.accent),
            ),
          );
        }

        if (detailState.viewStatus == ViewStatus.failure && book == null) {
          return Scaffold(
            backgroundColor: jt.backgroundGradient.first,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              title: Text(
                'Journey map',
                style: AppTypography.brandMark.copyWith(
                  fontSize: 30,
                  color: Colors.white,
                ),
              ),
            ),
            body: _JourneyLoadFailure(
              message:
                  detailState.message ??
                  'We could not open this constellation right now.',
              onRetry: () {
                context.read<BookDetailCubit>().loadBook(bookId);
                context.read<BookJourneyCubit>().loadProgress(bookId);
              },
            ),
          );
        }

        if (book == null || book.journey.nodes.isEmpty) {
          return Scaffold(
            backgroundColor: jt.backgroundGradient.first,
            body: const SizedBox.shrink(),
          );
        }

        return BlocBuilder<BookJourneyCubit, BookJourneyState>(
          builder: (context, journeyState) {
            final selectedNode =
                journeyState.selectedNode(book.journey) ??
                book.journey.nodes.first;
            final currentNode = journeyState.currentNode(book.journey);
            final currentIndex = math.max(
              0,
              journeyState.indexOfNode(book.journey, currentNode),
            );
            final isCompletedJourney =
                journeyState.userBook?.status == UserBookStatus.completed;
            final showSelectedNodeActions =
                journeyState.selectedNodeId != null &&
                (currentNode == null || selectedNode.id != currentNode.id);
            final showCompletionAction =
                journeyState.hasStarted &&
                !isCompletedJourney &&
                currentNode != null &&
                currentNode.id == book.journey.nodes.last.id;
            final currentChapterId =
                currentNode?.chapterId ??
                journeyState.userBook?.progress?.currentChapterId;

            return _JourneyScreenScaffold(
              bookId: bookId,
              book: book,
              journeyState: journeyState,
              currentNode: currentNode,
              selectedNode: selectedNode,
              currentIndex: currentIndex,
              currentChapterId: currentChapterId,
              showSelectedNodeActions: showSelectedNodeActions,
              showCompletionAction: showCompletionAction,
            );
          },
        );
      },
    );
  }
}

class _JourneyScreenScaffold extends StatefulWidget {
  const _JourneyScreenScaffold({
    required this.bookId,
    required this.book,
    required this.journeyState,
    required this.currentNode,
    required this.selectedNode,
    required this.currentIndex,
    required this.currentChapterId,
    required this.showSelectedNodeActions,
    required this.showCompletionAction,
  });

  final String bookId;
  final BookDetail book;
  final BookJourneyState journeyState;
  final JourneyNode? currentNode;
  final JourneyNode selectedNode;
  final int currentIndex;
  final String? currentChapterId;
  final bool showSelectedNodeActions;
  final bool showCompletionAction;

  @override
  State<_JourneyScreenScaffold> createState() => _JourneyScreenScaffoldState();
}

class _JourneyScreenScaffoldState extends State<_JourneyScreenScaffold> {
  bool _constellationAtBottom = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didUpdateWidget(covariant _JourneyScreenScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: jt.backgroundGradient.first,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(
          'Journey: ${widget.book.title}',
          style: AppTypography.brandMark.copyWith(
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        actions: [
          if (widget.journeyState.hasStarted)
            IconButton(
              tooltip: 'Open current reflections',
              onPressed: () => context.push(
                _thoughtsRoute(widget.book.id, widget.currentChapterId),
              ),
              icon: const Icon(Icons.forum_outlined),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: jt.backgroundGradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _JourneyBackdropPainter(jt: jt)),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.showSelectedNodeActions
                  ? () => context.read<BookJourneyCubit>().clearSelection()
                  : null,
              child: SafeArea(
                child: RefreshIndicator(
                  color: jt.accent,
                  backgroundColor: jt.backgroundGradient[1],
                  onRefresh: () async {
                    context.read<BookDetailCubit>().loadBook(widget.bookId);
                    await context.read<BookJourneyCubit>().loadProgress(
                      widget.bookId,
                    );
                  },
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenH,
                      AppSpacing.sm,
                      AppSpacing.screenH,
                      AppSpacing.xxxl,
                    ),
                    children: [
                      if (widget.journeyState.message != null) ...[
                        _JourneyMessageBanner(
                          message: widget.journeyState.message!,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                      _ConstellationPanel(
                        book: widget.book,
                        state: widget.journeyState,
                        currentIndex: widget.currentIndex,
                        selectedNode: widget.selectedNode,
                        showSelectedNodeActions: widget.showSelectedNodeActions,
                        showFloatingActions:
                            widget.showSelectedNodeActions &&
                            !_constellationAtBottom,
                        showCompletionAction: widget.showCompletionAction,
                        onNodeTap: _handleNodeTap,
                        onConstellationBottomChanged:
                            _handleConstellationBottomChanged,
                        onTravelHere: () async {
                          final router = GoRouter.of(context);
                          final cubit = context.read<BookJourneyCubit>();
                          await cubit.travelToNode(
                            widget.book.id,
                            journey: widget.book.journey,
                            node: widget.selectedNode,
                          );

                          if (!mounted || cubit.state.message != null) {
                            return;
                          }

                          await Future<void>.delayed(
                            const Duration(milliseconds: 650),
                          );

                          if (!mounted) {
                            return;
                          }

                          router.push(
                            _thoughtsRoute(
                              widget.book.id,
                              widget.selectedNode.chapterId,
                            ),
                          );
                        },
                        onViewReflections: () {
                          context.push(
                            _thoughtsRoute(
                              widget.book.id,
                              widget.selectedNode.chapterId,
                            ),
                          );
                        },
                        onMarkCompleted: () {
                          context.read<BookJourneyCubit>().markJourneyCompleted(
                            widget.book.id,
                            selectedNodeId: widget.currentNode?.id,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _JourneySummaryPanel(
                        book: widget.book,
                        state: widget.journeyState,
                        currentNode: widget.currentNode,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNodeTap(JourneyNode node) {
    final cubit = context.read<BookJourneyCubit>();
    final isCurrentNode =
        widget.currentNode != null && node.id == widget.currentNode!.id;
    final isSelectedNonActive =
        widget.journeyState.selectedNodeId == node.id && !isCurrentNode;

    if (isCurrentNode) {
      cubit.clearSelection();
      context.push(_thoughtsRoute(widget.book.id, node.chapterId));
      return;
    }

    if (isSelectedNonActive) {
      cubit.clearSelection();
      return;
    }

    cubit.selectNode(node.id);
  }

  void _handleConstellationBottomChanged(bool atBottom) {
    if (!mounted || atBottom == _constellationAtBottom) {
      return;
    }

    setState(() {
      _constellationAtBottom = atBottom;
    });
  }
}

class _JourneySummaryPanel extends StatefulWidget {
  const _JourneySummaryPanel({
    required this.book,
    required this.state,
    required this.currentNode,
  });

  final BookDetail book;
  final BookJourneyState state;
  final JourneyNode? currentNode;

  @override
  State<_JourneySummaryPanel> createState() => _JourneySummaryPanelState();
}

class _JourneySummaryPanelState extends State<_JourneySummaryPanel> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jt = context.watch<JourneyThemeCubit>().state;
    final progressPercent =
        widget.state.userBook?.progress?.progressPercent ?? 0;
    final currentLabel = widget.currentNode == null
        ? 'Choose a node to begin this reading journey.'
        : _nodeEyebrow(widget.currentNode!);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [jt.cardStart, jt.cardMid, jt.cardEnd],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookCoverArt(
                      title: widget.book.title,
                      coverUrl: widget.book.coverUrl,
                      width: 84,
                      height: 120,
                      borderRadius: AppSpacing.radiusMd,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.book.title,
                            style: AppTypography.brandMark.copyWith(
                              fontSize: 34,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            widget.book.author,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.76),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            child: LinearProgressIndicator(
                              value: progressPercent / 100,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.12,
                              ),
                              color: jt.accent,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            widget.state.userBook?.status ==
                                    UserBookStatus.completed
                                ? 'The full path has been traveled.'
                                : widget.state.hasStarted
                                ? '${progressPercent.round()}% of the path is behind you.'
                                : 'No progress yet. Tap a node to choose where this journey begins.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: _isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            _HeroPill(
                              label: widget.book.journey.isChapterMode
                                  ? '${widget.book.journey.nodes.length} chapter stars'
                                  : 'Single book node',
                              color: jt.accent,
                            ),
                            _HeroPill(
                              label:
                                  widget.state.userBook?.status ==
                                      UserBookStatus.completed
                                  ? 'Journey completed'
                                  : widget.state.hasStarted
                                  ? 'Journey in progress'
                                  : 'Journey preview',
                              color: jt.secondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Current stop',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          currentLabel,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          widget.book.journey.isChapterMode
                              ? 'This constellation opens the book as a chapter path. Each star is a stop where reflections, highlights, and shared reading moments can gather.'
                              : 'This book is traveling as a single-node journey for now, so every reflection and checkpoint stays anchored to the book as a whole until chapter data arrives.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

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
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTypography.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _ConstellationPanel extends StatelessWidget {
  const _ConstellationPanel({
    required this.book,
    required this.state,
    required this.currentIndex,
    required this.selectedNode,
    required this.showSelectedNodeActions,
    required this.showFloatingActions,
    required this.showCompletionAction,
    required this.onNodeTap,
    required this.onConstellationBottomChanged,
    required this.onTravelHere,
    required this.onViewReflections,
    required this.onMarkCompleted,
  });

  final BookDetail book;
  final BookJourneyState state;
  final int currentIndex;
  final JourneyNode selectedNode;
  final bool showSelectedNodeActions;
  final bool showFloatingActions;
  final bool showCompletionAction;
  final ValueChanged<JourneyNode> onNodeTap;
  final ValueChanged<bool> onConstellationBottomChanged;
  final VoidCallback onTravelHere;
  final VoidCallback onViewReflections;
  final VoidCallback onMarkCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Constellation path',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                tooltip: 'About constellation path',
                onPressed: () => _showConstellationInfo(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 28,
                  height: 28,
                ),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.info_outline_rounded, size: 18),
                color: Colors.white.withValues(alpha: 0.82),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Stack(
              children: [
                _ConstellationMap(
                  journey: book.journey,
                  state: state,
                  currentIndex: currentIndex,
                  selectedNode: selectedNode,
                  extraBottomInset: showSelectedNodeActions ? 112 : 0,
                  onBottomReachedChanged: onConstellationBottomChanged,
                  onNodeTap: onNodeTap,
                ),
                if (showFloatingActions)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: AppSpacing.lg,
                    child: Align(
                      child: FractionallySizedBox(
                        widthFactor: 0.78,
                        child: _FloatingNodeActionBar(
                          node: selectedNode,
                          state: state,
                          currentNode: state.currentNode(book.journey),
                          onTravelHere: onTravelHere,
                          onViewReflections: onViewReflections,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (showCompletionAction) ...[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: state.isBusy ? null : onMarkCompleted,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                ),
                icon: state.isMarkingComplete
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.flag_circle_rounded),
                label: Text(
                  state.isMarkingComplete
                      ? 'Marking complete'
                      : 'Mark Journey Completed',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showConstellationInfo(BuildContext context) {
    final jt = context.read<JourneyThemeCubit>().state;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: jt.composerGradient.first,
        title: Text(
          'Constellation path',
          style: AppTypography.brandMark.copyWith(
            fontSize: 28,
            color: Colors.white,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The constellation path is your reading map for this book. Each node marks a chapter stop, or a single book-level stop when chapter data is limited.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.84),
                height: 1.55,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Node states',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _LegendChip(
                  label: 'Unread',
                  color: jt.unreadNodeEnd,
                  icon: Icons.radio_button_unchecked_rounded,
                ),
                _LegendChip(
                  label: 'Current',
                  color: jt.accent,
                  icon: Icons.auto_awesome_rounded,
                ),
                _LegendChip(
                  label: 'Completed',
                  color: jt.secondary,
                  icon: Icons.check_circle_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Tap the current node to open its reflections. Tap another node to preview that stop, move your active reading position there, or open its reflections without changing your place first.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.84),
                height: 1.55,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ConstellationMap extends StatefulWidget {
  const _ConstellationMap({
    required this.journey,
    required this.state,
    required this.currentIndex,
    required this.selectedNode,
    required this.extraBottomInset,
    required this.onBottomReachedChanged,
    required this.onNodeTap,
  });

  final BookJourney journey;
  final BookJourneyState state;
  final int currentIndex;
  final JourneyNode selectedNode;
  final double extraBottomInset;
  final ValueChanged<bool> onBottomReachedChanged;
  final ValueChanged<JourneyNode> onNodeTap;

  @override
  State<_ConstellationMap> createState() => _ConstellationMapState();
}

class _ConstellationMapState extends State<_ConstellationMap> {
  late final ScrollController _scrollController;
  int? _lastCenteredIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_notifyScrollPosition);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _notifyScrollPosition(),
    );
  }

  @override
  void didUpdateWidget(covariant _ConstellationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _lastCenteredIndex = null;
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _notifyScrollPosition(),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_notifyScrollPosition)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return LayoutBuilder(
      builder: (context, constraints) {
        final mapWidth = constraints.maxWidth;
        final positions = _buildNodePositions(
          nodeCount: widget.journey.nodes.length,
          width: mapWidth,
        );
        final mapHeight =
            (positions.isEmpty
                    ? 240
                    : positions.last.dy + 120 + widget.extraBottomInset)
                .clamp(240, 2200)
                .toDouble();
        final selectedIndex = math.max(
          0,
          widget.state.indexOfNode(widget.journey, widget.selectedNode),
        );
        final visibleNodeCount = math.min(widget.journey.nodes.length, 4);
        final targetViewportHeight = 176.0 + ((visibleNodeCount - 1) * 124.0);
        final viewportHeight = math.min(mapHeight, targetViewportHeight);

        _centerAroundCurrentNode(
          positions: positions,
          mapHeight: mapHeight,
          viewportHeight: viewportHeight,
        );

        return TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          tween: Tween<double>(
            begin: 0,
            end: widget.state.hasStarted ? widget.currentIndex.toDouble() : 0,
          ),
          builder: (context, animatedIndex, child) {
            return Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SizedBox(
                height: viewportHeight,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: SizedBox(
                    height: mapHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _ConstellationPainter(
                              positions: positions,
                              activeIndex: animatedIndex,
                              showActivePath: widget.state.hasStarted,
                              selectedIndex: selectedIndex,
                              jt: jt,
                            ),
                          ),
                        ),
                        for (
                          var index = 0;
                          index < widget.journey.nodes.length;
                          index++
                        )
                          _buildNode(
                            context,
                            node: widget.journey.nodes[index],
                            position: positions[index],
                            state: widget.state.statusForNode(
                              widget.journey,
                              widget.journey.nodes[index],
                            ),
                            isSelected:
                                widget.journey.nodes[index].id ==
                                widget.selectedNode.id,
                            width: mapWidth,
                            jt: jt,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _centerAroundCurrentNode({
    required List<Offset> positions,
    required double mapHeight,
    required double viewportHeight,
  }) {
    if (_lastCenteredIndex == widget.currentIndex) {
      return;
    }

    final anchorIndex = math.max(0, widget.currentIndex - 1);
    final rawOffset = positions[anchorIndex].dy - 60;
    final maxOffset = math.max(0.0, mapHeight - viewportHeight);
    final targetOffset = rawOffset.clamp(0.0, maxOffset);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
      _lastCenteredIndex = widget.currentIndex;
      _notifyScrollPosition();
    });
  }

  void _notifyScrollPosition() {
    if (!_scrollController.hasClients) {
      widget.onBottomReachedChanged(false);
      return;
    }

    final atBottom =
        _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 1;
    widget.onBottomReachedChanged(atBottom);
  }

  List<Offset> _buildNodePositions({
    required int nodeCount,
    required double width,
  }) {
    if (nodeCount <= 1) {
      return [Offset(width / 2, 100)];
    }

    const laneFractions = [0.2, 0.72, 0.34, 0.78, 0.28, 0.64];
    final horizontalPadding = math.min(82.0, width * 0.22);
    final minX = horizontalPadding;
    final maxX = width - horizontalPadding;

    return List<Offset>.generate(nodeCount, (index) {
      final lane = laneFractions[index % laneFractions.length];
      final wave = math.sin(index * 0.9) * math.min(width * 0.05, 20);
      final rawX = (width * lane) + wave;
      final y = 86.0 + (index * 132.0);

      return Offset(rawX.clamp(minX, maxX), y);
    });
  }

  Widget _buildNode(
    BuildContext context, {
    required JourneyNode node,
    required Offset position,
    required JourneyNodeStatus state,
    required bool isSelected,
    required double width,
    required JourneyTheme jt,
  }) {
    final nodeWidth = math.min(168.0, width * 0.38);
    final left = (position.dx - (nodeWidth / 2)).clamp(0.0, width - nodeWidth);

    return Positioned(
      left: left,
      top: position.dy - 50,
      width: nodeWidth,
      child: _JourneyNodeOrb(
        node: node,
        state: state,
        isSelected: isSelected,
        onTap: () => widget.onNodeTap(node),
        jt: jt,
      ),
    );
  }
}

class _JourneyNodeOrb extends StatelessWidget {
  const _JourneyNodeOrb({
    required this.node,
    required this.state,
    required this.isSelected,
    required this.onTap,
    required this.jt,
  });

  final JourneyNode node;
  final JourneyNodeStatus state;
  final bool isSelected;
  final VoidCallback onTap;
  final JourneyTheme jt;

  @override
  Widget build(BuildContext context) {
    final palette = _JourneyNodePalette.fromState(
      state,
      isSelected: isSelected,
      jt: jt,
    );
    final theme = Theme.of(context);

    return AnimatedScale(
      scale: isSelected ? 1.04 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              width: isSelected ? 64 : 56,
              height: isSelected ? 64 : 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: palette.gradient,
                border: Border.all(color: palette.strokeColor, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: palette.glowColor,
                    blurRadius: isSelected ? 24 : 16,
                    spreadRadius: isSelected ? 4 : 1,
                  ),
                ],
              ),
              child: Icon(
                palette.icon,
                color: Colors.white,
                size: isSelected ? 26 : 22,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isSelected ? 0.14 : 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: palette.strokeColor.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    _nodeEyebrow(node),
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: palette.labelColor,
                    ),
                  ),
                  if (_hasDistinctNodeTitle(node)) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      node.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingNodeActionBar extends StatelessWidget {
  const _FloatingNodeActionBar({
    required this.node,
    required this.state,
    required this.currentNode,
    required this.onTravelHere,
    required this.onViewReflections,
  });

  final JourneyNode node;
  final BookJourneyState state;
  final JourneyNode? currentNode;
  final VoidCallback onTravelHere;
  final VoidCallback onViewReflections;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: Container(
        key: ValueKey(node.id),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          color: jt.composerGradient.first.withValues(alpha: 0.96),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.24),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stackButtons = constraints.maxWidth < 540;
            final travelLabel = currentNode == null
                ? 'Start Here'
                : 'Travel Here';
            final travelButton = FilledButton.icon(
              onPressed: state.isBusy ? null : onTravelHere,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.deepSea,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              ),
              icon: state.isUpdatingProgress || state.isStarting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.flight_takeoff_rounded),
              label: Text(travelLabel),
            );
            final reflectionsButton = OutlinedButton.icon(
              onPressed: state.isBusy ? null : onViewReflections,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              ),
              icon: const Icon(Icons.forum_outlined),
              label: const Text('View Reflections'),
            );

            if (stackButtons) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  travelButton,
                  const SizedBox(height: AppSpacing.sm),
                  reflectionsButton,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: travelButton),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: reflectionsButton),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JourneyLoadFailure extends StatelessWidget {
  const _JourneyLoadFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jt = context.watch<JourneyThemeCubit>().state;

    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 36,
                color: jt.accent,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}

class _JourneyMessageBanner extends StatelessWidget {
  const _JourneyMessageBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: jt.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: jt.accent.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: jt.accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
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
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Text(label, style: AppTypography.caption.copyWith(color: color)),
    );
  }
}

class _ConstellationPainter extends CustomPainter {
  const _ConstellationPainter({
    required this.positions,
    required this.activeIndex,
    required this.showActivePath,
    required this.selectedIndex,
    required this.jt,
  });

  final List<Offset> positions;
  final double activeIndex;
  final bool showActivePath;
  final int selectedIndex;
  final JourneyTheme jt;

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: [jt.pathActiveStart, jt.pathActiveEnd],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final selectedPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (var index = 0; index < positions.length - 1; index++) {
      final start = positions[index];
      final end = positions[index + 1];
      canvas.drawLine(start, end, basePaint);

      if (showActivePath) {
        final segmentProgress = (activeIndex - index).clamp(0.0, 1.0);

        if (segmentProgress > 0) {
          final activeEnd = Offset.lerp(start, end, segmentProgress)!;
          canvas.drawLine(start, activeEnd, activePaint);
        }
      }
    }

    if (selectedIndex >= 0 && selectedIndex < positions.length) {
      canvas.drawCircle(positions[selectedIndex], 38, selectedPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationPainter oldDelegate) {
    return oldDelegate.positions != positions ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.showActivePath != showActivePath ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.jt != jt;
  }
}

class _JourneyBackdropPainter extends CustomPainter {
  _JourneyBackdropPainter({required this.jt});

  final JourneyTheme jt;

  @override
  void paint(Canvas canvas, Size size) {
    final hazePaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              jt.hazeAccent.withValues(alpha: 0.18),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.82, size.height * 0.24),
              radius: math.min(size.width, size.height) * 0.34,
            ),
          );
    canvas.drawRect(Offset.zero & size, hazePaint);

    final deepHazePaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              jt.hazeDeep.withValues(alpha: 0.28),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.18, size.height * 0.7),
              radius: math.min(size.width, size.height) * 0.38,
            ),
          );
    canvas.drawRect(Offset.zero & size, deepHazePaint);

    final starColors = jt.starColors;
    for (var index = 0; index < 32; index++) {
      final dx = (size.width * ((index % 8) + 1)) / 9;
      final dy = (size.height * ((index % 11) + 1)) / 12;
      final radius = index % 5 == 0 ? 2.2 : 1.2;
      final paint = Paint()..color = starColors[index % starColors.length];
      canvas.drawCircle(
        Offset(dx + math.sin(index.toDouble()) * 12, dy),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _JourneyBackdropPainter oldDelegate) =>
      oldDelegate.jt != jt;
}

class _JourneyNodePalette {
  const _JourneyNodePalette({
    required this.gradient,
    required this.strokeColor,
    required this.glowColor,
    required this.labelColor,
    required this.icon,
  });

  final Gradient gradient;
  final Color strokeColor;
  final Color glowColor;
  final Color labelColor;
  final IconData icon;

  factory _JourneyNodePalette.fromState(
    JourneyNodeStatus state, {
    required bool isSelected,
    required JourneyTheme jt,
  }) {
    switch (state) {
      case JourneyNodeStatus.completed:
        return _JourneyNodePalette(
          gradient: LinearGradient(
            colors: [jt.completedNodeStart, jt.completedNodeEnd],
          ),
          strokeColor: Colors.white.withValues(alpha: 0.7),
          glowColor: jt.secondary.withValues(alpha: isSelected ? 0.42 : 0.28),
          labelColor: jt.secondary,
          icon: Icons.check_rounded,
        );
      case JourneyNodeStatus.current:
        return _JourneyNodePalette(
          gradient: LinearGradient(
            colors: [jt.currentNodeStart, jt.currentNodeEnd],
          ),
          strokeColor: Colors.white,
          glowColor: jt.accent.withValues(
            alpha: isSelected ? 0.5 : 0.34,
          ),
          labelColor: jt.accent,
          icon: Icons.auto_awesome_rounded,
        );
      case JourneyNodeStatus.unread:
        return _JourneyNodePalette(
          gradient: LinearGradient(
            colors: [jt.unreadNodeStart, jt.unreadNodeEnd],
          ),
          strokeColor: Colors.white.withValues(alpha: 0.4),
          glowColor: Colors.white.withValues(alpha: isSelected ? 0.18 : 0.1),
          labelColor: Colors.white.withValues(alpha: 0.72),
          icon: Icons.radio_button_unchecked_rounded,
        );
    }
  }
}

String _thoughtsRoute(String bookId, String? chapterId) {
  if (chapterId == null || chapterId.isEmpty) {
    return '/book/$bookId/thoughts';
  }

  return '/book/$bookId/thoughts?chapterId=$chapterId';
}

String _nodeEyebrow(JourneyNode node) {
  return node.subtitle ??
      (node.type == JourneyNodeType.chapter ? 'Chapter node' : 'Book node');
}

bool _hasDistinctNodeTitle(JourneyNode node) {
  final trimmedTitle = node.title.trim();
  if (trimmedTitle.isEmpty) {
    return false;
  }

  final subtitle = node.subtitle?.trim();
  if (subtitle == null || subtitle.isEmpty) {
    return true;
  }

  return trimmedTitle.toLowerCase() != subtitle.toLowerCase();
}
