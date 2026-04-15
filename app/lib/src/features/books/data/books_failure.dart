class BooksFailure implements Exception {
  const BooksFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
