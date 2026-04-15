import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/core/theme/journey_theme.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/books/models/book_detail.dart';
import 'package:margalia_app/src/features/books/models/chapter_summary.dart';
import 'package:margalia_app/src/features/profile/presentation/cubit/journey_theme_cubit.dart';
import 'package:margalia_app/src/features/thoughts/data/thoughts_repository.dart';
import 'package:margalia_app/src/features/thoughts/models/chapter_thought.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_highlight.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_media.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_tag.dart';
import 'package:margalia_app/src/features/thoughts/models/thought_types.dart';
import 'package:margalia_app/src/features/thoughts/presentation/cubit/book_thoughts_cubit.dart';
import 'package:margalia_app/src/features/thoughts/presentation/cubit/book_thoughts_state.dart';
import 'package:mime/mime.dart';

class BookThoughtsScreen extends StatefulWidget {
  const BookThoughtsScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<BookThoughtsScreen> createState() => _BookThoughtsScreenState();
}

class _BookThoughtsScreenState extends State<BookThoughtsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _visibilityHoldController;
  bool _blurOtherReaders = true;
  bool _holdCompleted = false;
  final Set<String> _manuallyRevealedThoughtIds = <String>{};

  double get _holdRevealProgress {
    final clampedProgress = _visibilityHoldController.value.clamp(0.0, 1.0);
    return Curves.easeInOutCubicEmphasized.transform(
      clampedProgress.toDouble(),
    );
  }

  @override
  void initState() {
    super.initState();
    _visibilityHoldController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..addListener(() {
            if (mounted) {
              setState(() {});
            }
          });
  }

  @override
  void dispose() {
    _visibilityHoldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.select(
      (AuthCubit cubit) => cubit.state.user?.id,
    );
    final jt = context.watch<JourneyThemeCubit>().state;

    return BlocBuilder<BookThoughtsCubit, BookThoughtsState>(
      builder: (context, state) {
        final book = state.book;

        if (state.viewStatus == ViewStatus.loading && book == null) {
          return Scaffold(
            backgroundColor: jt.backgroundGradient.first,
            body: Center(
              child: CircularProgressIndicator(color: jt.accent),
            ),
          );
        }

        if (book == null) {
          return Scaffold(
            backgroundColor: jt.backgroundGradient.first,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              title: Text(
                'In-book thoughts',
                style: AppTypography.brandMark.copyWith(
                  fontSize: 28,
                  color: Colors.white,
                ),
              ),
            ),
            body: _FailureState(
              message:
                  state.message ??
                  'We could not open this in-book thought space yet.',
              onRetry: () =>
                  context.read<BookThoughtsCubit>().load(widget.bookId),
            ),
          );
        }

        final activeChapter = state.activeChapter();

        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: jt.backgroundGradient.first,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: Text(
              book.title,
              style: AppTypography.brandMark.copyWith(
                fontSize: 28,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'New reflection',
                onPressed: () => _openComposer(context, state),
                icon: const Icon(Icons.add_rounded),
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
                    child: CustomPaint(painter: _ThoughtsBackdropPainter(jt: jt)),
                  ),
                ),
                SafeArea(
                  child: RefreshIndicator(
            color: jt.accent,
            backgroundColor: jt.backgroundGradient[1],
            onRefresh: () => context.read<BookThoughtsCubit>().load(
              widget.bookId,
              chapterId: state.activeChapterId,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.sm,
                AppSpacing.screenH,
                AppSpacing.xxxl,
              ),
              children: [
                _ScopeStrip(
                  book: book,
                  activeChapterId: state.activeChapterId,
                  onSelected: (chapterId) {
                    context.read<BookThoughtsCubit>().selectScope(
                      widget.bookId,
                      chapterId: chapterId,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _ReflectionsHeader(
                  book: book,
                  activeChapter: activeChapter,
                  blurOtherReaders: _blurOtherReaders,
                  holdProgress: _holdRevealProgress,
                  onHoldStart: _startVisibilityHold,
                  onHoldEnd: _stopVisibilityHold,
                ),
                if (state.isSwitchingScope) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      color: jt.accent,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                if (state.message != null) ...[
                  _MessageBanner(message: state.message!),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (!state.hasStarted) ...[
                  _JourneyGate(
                    book: book,
                    isStarting: state.isStartingJourney,
                    onStart: () => context
                        .read<BookThoughtsCubit>()
                        .startJourney(widget.bookId),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (state.thoughts.isEmpty)
                  _EmptyThoughtsState(
                    hasStarted: state.hasStarted,
                    activeChapter: activeChapter,
                  )
                else
                  ...state.thoughts.map(
                    (thought) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: _ThoughtCard(
                        thought: thought,
                        currentUserId: currentUserId,
                        revealProgress: _revealProgressForThought(
                          thought,
                          currentUserId,
                        ),
                        onRevealTap: () => _revealThought(thought.id),
                      ),
                    ),
                  ),
                if (state.hasMore) ...[
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: state.isLoadingMore
                          ? null
                          : () => context.read<BookThoughtsCubit>().loadMore(
                              widget.bookId,
                            ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      icon: state.isLoadingMore
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: jt.accent,
                              ),
                            )
                          : const Icon(Icons.expand_more_rounded),
                      label: Text(
                        state.isLoadingMore
                            ? 'Loading more'
                            : 'Load more thoughts',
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
          ),
        );
      },
    );
  }

  Future<void> _openComposer(
    BuildContext context,
    BookThoughtsState state,
  ) async {
    final cubit = context.read<BookThoughtsCubit>();

    if (!state.hasStarted) {
      await cubit.startJourney(widget.bookId);
      if (!context.mounted || !cubit.state.hasStarted) {
        return;
      }
    }

    final latestState = cubit.state;
    if (!context.mounted || latestState.book == null) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: _ThoughtComposerSheet(
          bookId: widget.bookId,
          activeChapter: latestState.activeChapter(),
        ),
      ),
    );
  }

  void _startVisibilityHold() {
    _holdCompleted = false;
    _visibilityHoldController
        .forward(from: 0)
        .orCancel
        .then((_) {
          if (!mounted) {
            return;
          }

          setState(() {
            _blurOtherReaders = !_blurOtherReaders;
            _holdCompleted = true;
          });
          _visibilityHoldController.value = 0;
        })
        .catchError((_) {});
  }

  void _stopVisibilityHold() {
    if (_holdCompleted) {
      _holdCompleted = false;
      return;
    }

    _visibilityHoldController.reverse(from: _visibilityHoldController.value);
  }

  double _revealProgressForThought(
    ChapterThought thought,
    String? currentUserId,
  ) {
    final isOwnThought = thought.author.id == currentUserId;
    if (isOwnThought || _manuallyRevealedThoughtIds.contains(thought.id)) {
      return 1;
    }

    final baseReveal = _blurOtherReaders ? 0.0 : 1.0;
    final targetReveal = _blurOtherReaders ? 1.0 : 0.0;

    return ui.lerpDouble(baseReveal, targetReveal, _holdRevealProgress)!;
  }

  void _revealThought(String thoughtId) {
    if (_manuallyRevealedThoughtIds.contains(thoughtId)) {
      return;
    }

    setState(() {
      _manuallyRevealedThoughtIds.add(thoughtId);
    });
  }
}

class _ScopeStrip extends StatelessWidget {
  const _ScopeStrip({
    required this.book,
    required this.activeChapterId,
    required this.onSelected,
  });

  final BookDetail book;
  final String? activeChapterId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    final chips = <Widget>[
      Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: ChoiceChip(
          label: Text(
            'Everything',
            style: TextStyle(
              color: activeChapterId == null
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.7),
            ),
          ),
          selected: activeChapterId == null,
          onSelected: (_) => onSelected(null),
          selectedColor: jt.accent.withValues(alpha: 0.28),
          backgroundColor: Colors.white.withValues(alpha: 0.06),
          side: BorderSide(
            color: activeChapterId == null
                ? jt.accent.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.1),
          ),
          checkmarkColor: jt.accent,
        ),
      ),
      ...book.chapters.map(
        (chapter) => Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: ChoiceChip(
            label: Text(
              'Ch ${chapter.number}',
              style: TextStyle(
                color: activeChapterId == chapter.id
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.7),
              ),
            ),
            selected: activeChapterId == chapter.id,
            onSelected: (_) => onSelected(chapter.id),
            selectedColor: jt.accent.withValues(alpha: 0.28),
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            side: BorderSide(
              color: activeChapterId == chapter.id
                  ? jt.accent.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.1),
            ),
            checkmarkColor: jt.accent,
          ),
        ),
      ),
    ];

    // BUG FIX 1: Wrap in dark Theme to prevent light Material theme from
    // overriding chip backgrounds (white-on-white).
    return Theme(
      data: ThemeData.dark().copyWith(
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white.withValues(alpha: 0.06),
          selectedColor: jt.accent.withValues(alpha: 0.28),
          labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          checkmarkColor: jt.accent,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: chips),
      ),
    );
  }
}

class _ReflectionsHeader extends StatelessWidget {
  const _ReflectionsHeader({
    required this.book,
    required this.activeChapter,
    required this.blurOtherReaders,
    required this.holdProgress,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final BookDetail book;
  final ChapterSummary? activeChapter;
  final bool blurOtherReaders;
  final double holdProgress;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerLabel = activeChapter == null
        ? 'Everything'
        : 'Chapter ${activeChapter!.number}';
    final title = activeChapter == null
        ? book.title
        : _hasDistinctReflectionTitle(activeChapter!)
        ? activeChapter!.title
        : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headerLabel,
                style: AppTypography.brandMark.copyWith(
                  fontSize: 34,
                  color: Colors.white,
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        _SpoilerHoldButton(
          blurOtherReaders: blurOtherReaders,
          holdProgress: holdProgress,
          onHoldStart: onHoldStart,
          onHoldEnd: onHoldEnd,
        ),
      ],
    );
  }
}

class _SpoilerHoldButton extends StatelessWidget {
  const _SpoilerHoldButton({
    required this.blurOtherReaders,
    required this.holdProgress,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  final bool blurOtherReaders;
  final double holdProgress;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Listener(
      onPointerDown: (_) => onHoldStart(),
      onPointerUp: (_) => onHoldEnd(),
      onPointerCancel: (_) => onHoldEnd(),
      child: Tooltip(
        message: blurOtherReaders
            ? 'Press and hold to reveal other readers'
            : 'Press and hold to blur other readers',
        child: SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: holdProgress,
                strokeWidth: 3,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                color: jt.accent,
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: ui.lerpDouble(42, 46, holdProgress) ?? 42,
                height: ui.lerpDouble(42, 46, holdProgress) ?? 42,
                decoration: BoxDecoration(
                  color: blurOtherReaders
                      ? jt.cardStart
                      : jt.accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: jt.accent.withValues(
                        alpha: ui.lerpDouble(0.0, 0.18, holdProgress) ?? 0,
                      ),
                      blurRadius: ui.lerpDouble(0, 16, holdProgress) ?? 0,
                      spreadRadius: ui.lerpDouble(0, 2, holdProgress) ?? 0,
                    ),
                  ],
                ),
                child: Icon(
                  blurOtherReaders
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: blurOtherReaders ? Colors.white : jt.accent,
                  size: ui.lerpDouble(20, 22, holdProgress) ?? 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JourneyGate extends StatelessWidget {
  const _JourneyGate({
    required this.book,
    required this.isStarting,
    required this.onStart,
  });

  final BookDetail book;
  final bool isStarting;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Start this journey first',
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            book.hasChapters
                ? 'Margalia keeps chapter thoughts attached to your personal reading path. Start the journey once, then you can write reflections anywhere along the chapter map.'
                : 'Margalia still treats this as a book-level journey. Start once, then your thoughts will gather around the single reflective node.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.72),
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: isStarting ? null : onStart,
            icon: isStarting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.auto_awesome_rounded),
            label: Text(isStarting ? 'Starting journey' : 'Start journey'),
          ),
        ],
      ),
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.message});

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

class _ThoughtCard extends StatelessWidget {
  const _ThoughtCard({
    required this.thought,
    required this.currentUserId,
    required this.revealProgress,
    required this.onRevealTap,
  });

  final ChapterThought thought;
  final String? currentUserId;
  final double revealProgress;
  final VoidCallback onRevealTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jt = context.watch<JourneyThemeCubit>().state;
    final shouldBlur = thought.author.id != currentUserId && revealProgress < 1;
    final scopeLabels = _thoughtLocationLabels(thought);
    final imageMedia = thought.media
        .where((item) => item.type == ThoughtMediaType.image)
        .toList(growable: false);
    final otherMedia = thought.media
        .where((item) => item.type != ThoughtMediaType.image)
        .toList(growable: false);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // BUG FIX 2: Apply transparency so the space backdrop shows through.
          colors: [
            jt.cardStart.withValues(alpha: 0.6),
            jt.cardEnd.withValues(alpha: 0.6),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  backgroundImage: thought.author.avatarUrl != null
                      ? NetworkImage(thought.author.avatarUrl!)
                      : null,
                  child: thought.author.avatarUrl == null
                      ? Text(
                          _initials(thought.author.name),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: jt.accent,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        thought.author.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _timestampLabel(thought.createdAt),
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.58),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: jt.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    border: Border.all(
                      color: jt.accent.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    thought.visibilityType.label,
                    style: AppTypography.caption.copyWith(
                      color: jt.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _ThoughtContentReveal(
              revealProgress: revealProgress,
              isInteractivelyBlurred: shouldBlur,
              onTapReveal: onRevealTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thought.text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.65,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  if (scopeLabels.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: scopeLabels
                            .map((label) => _MetaPill(label: label))
                            .toList(growable: false),
                      ),
                    ),
                  ],
                  if (thought.tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: thought.tags
                            .map((tag) => _TagChip(tag: tag))
                            .toList(growable: false),
                      ),
                    ),
                  ],
                  if (thought.highlights.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    ...thought.highlights.map(
                      (highlight) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _HighlightBlock(highlight: highlight),
                      ),
                    ),
                  ],
                  if (imageMedia.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: imageMedia
                          .map((media) => _ImageAttachmentCard(media: media))
                          .toList(growable: false),
                    ),
                  ],
                  if (otherMedia.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    ...otherMedia.map(
                      (media) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _AttachmentRow(media: media),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
    );
  }

  String _initials(String value) {
    final parts = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList(growable: false);

    if (parts.isEmpty) {
      return 'R';
    }

    return parts.map((part) => part[0].toUpperCase()).join();
  }

  String _timestampLabel(DateTime timestamp) {
    final monthLabels = const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final local = timestamp.toLocal();
    final month = monthLabels[local.month - 1];
    final hour = local.hour == 0
        ? 12
        : local.hour > 12
        ? local.hour - 12
        : local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final meridiem = local.hour >= 12 ? 'PM' : 'AM';

    return '$month ${local.day} at $hour:$minute $meridiem';
  }
}

class _ThoughtContentReveal extends StatelessWidget {
  const _ThoughtContentReveal({
    required this.revealProgress,
    required this.isInteractivelyBlurred,
    required this.onTapReveal,
    required this.child,
  });

  final double revealProgress;
  final bool isInteractivelyBlurred;
  final VoidCallback onTapReveal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;
    final revealCurve = Curves.easeOutCubic.transform(revealProgress);
    final sigma = ui.lerpDouble(22, 0, revealCurve) ?? 0;
    final overlayOpacity = ui.lerpDouble(0.28, 0, revealCurve) ?? 0;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: isInteractivelyBlurred ? onTapReveal : null,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: child,
            ),
          ),
          if (isInteractivelyBlurred)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: jt.backgroundGradient.first.withValues(alpha: overlayOpacity + 0.3),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: jt.cardStart.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    'Tap to reveal',
                    style: AppTypography.caption.copyWith(
                      color: jt.accent,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 11,
          color: Colors.white.withValues(alpha: 0.76),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final ThoughtTag tag;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;
    final isEmotion = tag.type == ThoughtTagType.emotion;
    final chipColor = isEmotion ? jt.accent : jt.secondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: chipColor.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isEmotion ? Icons.favorite_rounded : Icons.tag_rounded,
            size: 12,
            color: chipColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            tag.label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightBlock extends StatelessWidget {
  const _HighlightBlock({required this.highlight});

  final ThoughtHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: jt.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: jt.accent.withValues(alpha: 0.18)),
      ),
      child: Text(
        '"${highlight.text}"',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: Colors.white.withValues(alpha: 0.86),
        ),
      ),
    );
  }
}

class _ImageAttachmentCard extends StatelessWidget {
  const _ImageAttachmentCard({required this.media});

  final ThoughtMedia media;

  @override
  Widget build(BuildContext context) {
    final hasUrl = media.url != null && media.url!.isNotEmpty;

    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Container(
              height: 132,
              width: double.infinity,
              color: Colors.white.withValues(alpha: 0.06),
              child: hasUrl
                  ? Image.network(media.url!, fit: BoxFit.cover)
                  : Icon(
                      Icons.image_not_supported_rounded,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            media.fileName ?? 'Image attachment',
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.66),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({required this.media});

  final ThoughtMedia media;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(Icons.graphic_eq_rounded, color: jt.accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              media.fileName ?? 'Voice attachment',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyThoughtsState extends StatelessWidget {
  const _EmptyThoughtsState({
    required this.hasStarted,
    required this.activeChapter,
  });

  final bool hasStarted;
  final ChapterSummary? activeChapter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jt = context.watch<JourneyThemeCubit>().state;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: jt.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: jt.accent,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            hasStarted
                ? 'No thoughts here yet.'
                : 'This space opens after the journey starts.',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            hasStarted
                ? activeChapter == null
                      ? 'Be the first to leave a whole-book reflection, attachment, or private note at the book-level node.'
                      : 'Be the first to leave a reflection for this chapter stop.'
                : 'Start the journey above and this chapter or book node will be ready for thoughts.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FailureState extends StatelessWidget {
  const _FailureState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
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
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThoughtsBackdropPainter extends CustomPainter {
  _ThoughtsBackdropPainter({required this.jt});

  final JourneyTheme jt;

  @override
  void paint(Canvas canvas, Size size) {
    // Nebula hazes matching the journey screen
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

    // Vibrant colored stars
    final starColors = jt.starColors;

    final rng = math.Random(42); // deterministic seed for consistent layout

    for (var index = 0; index < 48; index++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final color = starColors[index % starColors.length];
      final baseRadius = index % 7 == 0
          ? 2.4
          : index % 4 == 0
              ? 1.8
              : 1.1;

      // Main star dot
      canvas.drawCircle(
        Offset(dx, dy),
        baseRadius,
        Paint()..color = color,
      );

      // Subtle glow on larger stars
      if (baseRadius > 1.5) {
        canvas.drawCircle(
          Offset(dx, dy),
          baseRadius * 2.8,
          Paint()..color = color.withValues(alpha: color.a * 0.3),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ThoughtsBackdropPainter oldDelegate) =>
      oldDelegate.jt != jt;
}

class _ThoughtComposerSheet extends StatefulWidget {
  const _ThoughtComposerSheet({
    required this.bookId,
    required this.activeChapter,
  });

  final String bookId;
  final ChapterSummary? activeChapter;

  @override
  State<_ThoughtComposerSheet> createState() => _ThoughtComposerSheetState();
}

class _ThoughtComposerSheetState extends State<_ThoughtComposerSheet> {
  static const _emotionPresets = [
    'Joy',
    'Sadness',
    'Awe',
    'Anger',
    'Fear',
    'Nostalgia',
    'Hope',
    'Tension',
    'Relief',
    'Love',
    'Grief',
    'Wonder',
  ];
  static const _themePresets = [
    'Identity',
    'Loss',
    'Family',
    'Power',
    'Freedom',
    'Betrayal',
    'Growth',
    'Mortality',
    'Justice',
    'Belonging',
    'Solitude',
    'Resilience',
  ];

  final _textController = TextEditingController();
  final _pageController = TextEditingController();
  final _selectedUserIdsController = TextEditingController();
  final _selectedClubIdsController = TextEditingController();
  final List<ThoughtImageDraft> _selectedImages = [];
  final List<ThoughtHighlightDraft> _highlights = [];
  final Set<String> _selectedEmotions = {};
  final Set<String> _selectedThemes = {};
  ThoughtVisibilityType _visibilityType = ThoughtVisibilityType.private;

  @override
  void dispose() {
    _textController.dispose();
    _pageController.dispose();
    _selectedUserIdsController.dispose();
    _selectedClubIdsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jt = context.watch<JourneyThemeCubit>().state;

    return BlocBuilder<BookThoughtsCubit, BookThoughtsState>(
      builder: (context, state) {
        return FractionallySizedBox(
          heightFactor: 0.94,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusXl),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: jt.composerGradient,
              ),
            ),
            // BUG FIX 3: Wrap content with Theme override so input hint text
            // uses the journey theme's input decoration and typed text is white.
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: jt.inputDecorationTheme,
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
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'New Chapter Thought',
                      style: AppTypography.brandMark.copyWith(
                        fontSize: 38,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.activeChapter == null
                          ? 'This will attach to the book-level node.'
                          : 'This will attach to Chapter ${widget.activeChapter!.number}: ${widget.activeChapter!.title}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.72),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Expanded(
                      child: ListView(
                        children: [
                          TextField(
                            controller: _textController,
                            maxLines: 7,
                            minLines: 6,
                            textCapitalization: TextCapitalization.sentences,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'What stayed with you?',
                              hintText:
                                  'Write the reflection, feeling, or question this part of the book pulled out of you.',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          TextField(
                            controller: _pageController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Page number (optional)',
                              hintText: '204',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('Visibility', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: ThoughtVisibilityType.values
                                .map(
                                  (value) => ChoiceChip(
                                    label: Text(value.label),
                                    selected: _visibilityType == value,
                                    onSelected: (_) {
                                      setState(() {
                                        _visibilityType = value;
                                      });
                                    },
                                  ),
                                )
                                .toList(growable: false),
                          ),
                          if (_visibilityType.requiresUserTargets) ...[
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _selectedUserIdsController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Target user ids',
                                hintText: 'reader-1, reader-2',
                              ),
                            ),
                          ],
                          if (_visibilityType.requiresClubTargets) ...[
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _selectedClubIdsController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Target club ids',
                                hintText: 'club-1, club-2',
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          Text('Emotions', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Tag the feelings this passage stirred up.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.58),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: _emotionPresets
                                .map(
                                  (label) => FilterChip(
                                    label: Text(label),
                                    selected: _selectedEmotions.contains(label),
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedEmotions.add(label);
                                        } else {
                                          _selectedEmotions.remove(label);
                                        }
                                      });
                                    },
                                  ),
                                )
                                .toList(growable: false),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Themes', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Mark the deeper threads running through this part of the book.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.58),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: _themePresets
                                .map(
                                  (label) => FilterChip(
                                    label: Text(label),
                                    selected: _selectedThemes.contains(label),
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedThemes.add(label);
                                        } else {
                                          _selectedThemes.remove(label);
                                        }
                                      });
                                    },
                                  ),
                                )
                                .toList(growable: false),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _ComposerSectionHeader(
                            title: 'Highlights',
                            subtitle:
                                'Add memorable lines or snippets even before book text extraction exists.',
                            actionLabel: 'Add highlight',
                            onAction: _openHighlightDialog,
                          ),
                          if (_highlights.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.md),
                            ..._highlights.asMap().entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _DraftHighlightRow(
                                  highlight: entry.value,
                                  onRemove: () {
                                    setState(() {
                                      _highlights.removeAt(entry.key);
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          _ComposerSectionHeader(
                            title: 'Attachments',
                            subtitle:
                                'Image uploads go through signed URLs. Voice recording stays stubbed for the next batch.',
                            actionLabel: 'Add images',
                            onAction: _pickImages,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: jt.accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusSm,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.keyboard_voice_outlined,
                                    color: jt.accent,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Voice notes',
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        'Stubbed for batch 4. The backend accepts voice media metadata once recording is wired.',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(alpha: 0.58),
                                              height: 1.45,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_selectedImages.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.md),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: _selectedImages
                                  .map(
                                    (image) => _DraftImageCard(
                                      image: image,
                                      onRemove: () {
                                        setState(() {
                                          _selectedImages.remove(image);
                                        });
                                      },
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: state.isSubmitting ? null : _submit,
                        icon: state.isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.publish_rounded),
                        label: Text(
                          state.isSubmitting
                              ? 'Publishing thought'
                              : 'Publish thought',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: state.isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Step back'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'gif'],
      withData: true,
    );

    if (!mounted || result == null) {
      return;
    }

    final picked = result.files
        .where((file) => file.bytes != null)
        .map(
          (file) => ThoughtImageDraft(
            fileName: file.name,
            bytes: file.bytes!,
            contentType:
                lookupMimeType(file.name, headerBytes: file.bytes) ??
                'image/jpeg',
          ),
        )
        .toList(growable: false);

    if (picked.isEmpty) {
      return;
    }

    setState(() {
      _selectedImages.addAll(picked);
    });
  }

  Future<void> _openHighlightDialog() async {
    final textController = TextEditingController();
    final startController = TextEditingController();
    final endController = TextEditingController();

    final result = await showDialog<ThoughtHighlightDraft>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add highlight'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  maxLines: 4,
                  minLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Highlighted text',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: startController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Start index (optional)',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: endController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'End index (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final text = textController.text.trim();
                if (text.isEmpty) {
                  return;
                }

                Navigator.of(dialogContext).pop(
                  ThoughtHighlightDraft(
                    text: text,
                    startIndex: int.tryParse(startController.text.trim()),
                    endIndex: int.tryParse(endController.text.trim()),
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    textController.dispose();
    startController.dispose();
    endController.dispose();

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _highlights.add(result);
    });
  }

  Future<void> _submit() async {
    final cubit = context.read<BookThoughtsCubit>();
    final text = _textController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a thought before publishing.')),
      );
      return;
    }

    final tags = <ThoughtTagDraft>[
      ..._selectedEmotions.map(
        (label) => ThoughtTagDraft(type: ThoughtTagType.emotion, label: label),
      ),
      ..._selectedThemes.map(
        (label) => ThoughtTagDraft(type: ThoughtTagType.theme, label: label),
      ),
    ];

    final thought = await cubit.createThought(
      widget.bookId,
      text: text,
      pageNumber: int.tryParse(_pageController.text.trim()),
      visibilityType: _visibilityType,
      targetUserIds: _splitIds(_selectedUserIdsController.text),
      targetClubIds: _splitIds(_selectedClubIdsController.text),
      highlights: _highlights,
      images: _selectedImages,
      tags: tags,
    );

    if (!mounted) {
      return;
    }

    if (thought == null) {
      final message =
          cubit.state.message ??
          'We could not publish this thought right now. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    Navigator.of(context).pop();
  }

  List<String> _splitIds(String value) {
    return value
        .split(',')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList(growable: false);
  }
}

bool _hasDistinctReflectionTitle(ChapterSummary chapter) {
  final normalizedTitle = chapter.title.trim().toLowerCase();
  if (normalizedTitle.isEmpty) {
    return false;
  }

  final chapterNumberLabel = 'chapter ${chapter.number}';
  return normalizedTitle != chapterNumberLabel;
}

String _chapterMetaLabel(ChapterSummary chapter) {
  if (_hasDistinctReflectionTitle(chapter)) {
    return 'Chapter ${chapter.number}: ${chapter.title}';
  }

  return 'Chapter ${chapter.number}';
}

List<String> _thoughtLocationLabels(ChapterThought thought) {
  final labels = <String>[
    thought.chapter == null
        ? 'Everything'
        : _chapterMetaLabel(thought.chapter!),
  ];

  if (thought.pageNumber != null) {
    labels.add('Page ${thought.pageNumber}');
  }

  return labels;
}

class _ComposerSectionHeader extends StatelessWidget {
  const _ComposerSectionHeader({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.58),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _DraftHighlightRow extends StatelessWidget {
  const _DraftHighlightRow({required this.highlight, required this.onRemove});

  final ThoughtHighlightDraft highlight;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final jt = context.watch<JourneyThemeCubit>().state;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: jt.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: jt.accent.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight.text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
                if (highlight.startIndex != null ||
                    highlight.endIndex != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Range: ${highlight.startIndex ?? '?'}-${highlight.endIndex ?? '?'}',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withValues(alpha: 0.52),
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
            tooltip: 'Remove highlight',
          ),
        ],
      ),
    );
  }
}

class _DraftImageCard extends StatelessWidget {
  const _DraftImageCard({required this.image, required this.onRemove});

  final ThoughtImageDraft image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 124,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Image.memory(
                  image.bytes,
                  width: 124,
                  height: 124,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                image.fileName,
                style: AppTypography.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.66),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton.filledTonal(
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
