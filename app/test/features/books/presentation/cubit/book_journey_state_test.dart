import 'package:flutter_test/flutter_test.dart';
import 'package:margalia_app/src/features/books/models/book_journey.dart';
import 'package:margalia_app/src/features/books/models/book_summary.dart';
import 'package:margalia_app/src/features/books/models/journey_node.dart';
import 'package:margalia_app/src/features/books/models/reading_progress.dart';
import 'package:margalia_app/src/features/books/models/user_book.dart';
import 'package:margalia_app/src/features/books/presentation/cubit/book_journey_state.dart';

void main() {
  group('BookJourneyState', () {
    final chapterJourney = BookJourney(
      mode: JourneyMode.chapter,
      nodes: const [
        JourneyNode(
          id: 'chapter-1',
          type: JourneyNodeType.chapter,
          title: 'Arrival',
          subtitle: 'Chapter 1',
          chapterId: 'chapter-1',
          number: 1,
        ),
        JourneyNode(
          id: 'chapter-2',
          type: JourneyNodeType.chapter,
          title: 'Turning',
          subtitle: 'Chapter 2',
          chapterId: 'chapter-2',
          number: 2,
        ),
        JourneyNode(
          id: 'chapter-3',
          type: JourneyNodeType.chapter,
          title: 'Release',
          subtitle: 'Chapter 3',
          chapterId: 'chapter-3',
          number: 3,
        ),
      ],
    );

    test('falls back to the current chapter when no node is selected', () {
      final state = BookJourneyState(
        hasStarted: true,
        userBook: _userBook(
          currentChapterId: 'chapter-2',
          status: UserBookStatus.reading,
        ),
      );

      expect(state.resolveSelectedNodeId(chapterJourney), 'chapter-2');
      expect(state.selectedNode(chapterJourney)?.id, 'chapter-2');
      expect(state.currentNode(chapterJourney)?.id, 'chapter-2');
    });

    test('marks earlier nodes completed and later nodes unread', () {
      final state = BookJourneyState(
        hasStarted: true,
        userBook: _userBook(
          currentChapterId: 'chapter-2',
          status: UserBookStatus.reading,
        ),
      );

      expect(
        state.statusForNode(chapterJourney, chapterJourney.nodes[0]),
        JourneyNodeStatus.completed,
      );
      expect(
        state.statusForNode(chapterJourney, chapterJourney.nodes[1]),
        JourneyNodeStatus.current,
      );
      expect(
        state.statusForNode(chapterJourney, chapterJourney.nodes[2]),
        JourneyNodeStatus.unread,
      );
    });

    test('treats every node as completed once the book is completed', () {
      final state = BookJourneyState(
        hasStarted: true,
        userBook: _userBook(
          currentChapterId: 'chapter-2',
          status: UserBookStatus.completed,
          progressPercent: 100,
        ),
      );

      expect(state.currentNode(chapterJourney)?.id, 'chapter-3');
      for (final node in chapterJourney.nodes) {
        expect(
          state.statusForNode(chapterJourney, node),
          JourneyNodeStatus.completed,
        );
      }
    });

    test('uses the first node for a started single-node journey', () {
      const bookJourney = BookJourney(
        mode: JourneyMode.book,
        nodes: [
          JourneyNode(
            id: 'book-node:1',
            type: JourneyNodeType.book,
            title: 'Whole book',
          ),
        ],
      );

      final state = BookJourneyState(
        hasStarted: true,
        userBook: _userBook(currentChapterId: null),
      );

      expect(state.currentNode(bookJourney)?.id, 'book-node:1');
      expect(
        state.statusForNode(bookJourney, bookJourney.nodes.first),
        JourneyNodeStatus.current,
      );
    });
  });
}

UserBook _userBook({
  required String? currentChapterId,
  UserBookStatus status = UserBookStatus.reading,
  double progressPercent = 33,
}) {
  final now = DateTime.utc(2026, 4, 14);

  return UserBook(
    id: 'user-book-1',
    status: status,
    startedAt: now,
    book: const BookSummary(
      id: 'book-1',
      title: 'Test Book',
      author: 'Margalia',
      hasChapters: true,
    ),
    progress: ReadingProgress(
      currentChapterId: currentChapterId,
      currentChapter: currentChapterId == null
          ? null
          : CurrentChapterInfo(
              id: currentChapterId,
              number: currentChapterId == 'chapter-3' ? 3 : 2,
              title: currentChapterId == 'chapter-3' ? 'Release' : 'Turning',
            ),
      currentPage: 40,
      progressPercent: progressPercent,
      startedAt: now,
      lastReadAt: now,
    ),
  );
}
