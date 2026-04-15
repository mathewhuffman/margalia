import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/books/models/book_journey.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';

enum JourneyNodeStatus { unread, current, completed }

class BookJourneyState extends Equatable {
  const BookJourneyState({
    this.viewStatus = ViewStatus.initial,
    this.userBook,
    this.hasStarted = false,
    this.isStarting = false,
    this.isUpdatingProgress = false,
    this.isMarkingComplete = false,
    this.selectedNodeId,
    this.message,
  });

  final ViewStatus viewStatus;
  final UserBook? userBook;
  final bool hasStarted;
  final bool isStarting;
  final bool isUpdatingProgress;
  final bool isMarkingComplete;
  final String? selectedNodeId;
  final String? message;

  bool get isBusy => isStarting || isUpdatingProgress || isMarkingComplete;

  JourneyNode? selectedNode(BookJourney journey) {
    final resolvedNodeId = resolveSelectedNodeId(journey);
    if (resolvedNodeId == null) {
      return null;
    }

    for (final node in journey.nodes) {
      if (node.id == resolvedNodeId) {
        return node;
      }
    }

    return null;
  }

  JourneyNode? currentNode(BookJourney journey) {
    if (!hasStarted || journey.nodes.isEmpty) {
      return null;
    }

    if (userBook?.status == UserBookStatus.completed) {
      return journey.nodes.last;
    }

    if (journey.isChapterMode) {
      final currentChapterId = userBook?.progress?.currentChapterId;

      if (currentChapterId != null) {
        for (final node in journey.nodes) {
          if (node.chapterId == currentChapterId) {
            return node;
          }
        }
      }
    }

    return journey.nodes.first;
  }

  JourneyNodeStatus statusForNode(BookJourney journey, JourneyNode node) {
    if (!hasStarted) {
      return JourneyNodeStatus.unread;
    }

    if (userBook?.status == UserBookStatus.completed) {
      return JourneyNodeStatus.completed;
    }

    if (!journey.isChapterMode) {
      return JourneyNodeStatus.current;
    }

    final currentIndex = indexOfNode(journey, currentNode(journey));
    final nodeIndex = indexOfNode(journey, node);

    if (nodeIndex < 0) {
      return JourneyNodeStatus.unread;
    }

    if (currentIndex <= 0) {
      return nodeIndex == currentIndex
          ? JourneyNodeStatus.current
          : JourneyNodeStatus.unread;
    }

    if (nodeIndex < currentIndex) {
      return JourneyNodeStatus.completed;
    }

    if (nodeIndex == currentIndex) {
      return JourneyNodeStatus.current;
    }

    return JourneyNodeStatus.unread;
  }

  int indexOfNode(BookJourney journey, JourneyNode? node) {
    if (node == null) {
      return -1;
    }

    return journey.nodes.indexWhere((item) => item.id == node.id);
  }

  String? resolveSelectedNodeId(BookJourney journey) {
    if (selectedNodeId != null) {
      final hasSelectedNode = journey.nodes.any(
        (node) => node.id == selectedNodeId,
      );

      if (hasSelectedNode) {
        return selectedNodeId;
      }
    }

    final currentNodeId = currentNode(journey)?.id;
    if (currentNodeId != null) {
      return currentNodeId;
    }

    if (journey.nodes.isEmpty) {
      return null;
    }

    return journey.nodes.first.id;
  }

  BookJourneyState copyWith({
    ViewStatus? viewStatus,
    UserBook? userBook,
    bool? hasStarted,
    bool? isStarting,
    bool? isUpdatingProgress,
    bool? isMarkingComplete,
    String? selectedNodeId,
    bool clearSelectedNodeId = false,
    String? message,
    bool clearMessage = false,
  }) {
    return BookJourneyState(
      viewStatus: viewStatus ?? this.viewStatus,
      userBook: userBook ?? this.userBook,
      hasStarted: hasStarted ?? this.hasStarted,
      isStarting: isStarting ?? this.isStarting,
      isUpdatingProgress: isUpdatingProgress ?? this.isUpdatingProgress,
      isMarkingComplete: isMarkingComplete ?? this.isMarkingComplete,
      selectedNodeId: clearSelectedNodeId
          ? null
          : selectedNodeId ?? this.selectedNodeId,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    viewStatus,
    userBook,
    hasStarted,
    isStarting,
    isUpdatingProgress,
    isMarkingComplete,
    selectedNodeId,
    message,
  ];
}
