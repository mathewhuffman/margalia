class ThoughtsFailure implements Exception {
  const ThoughtsFailure(this.message);

  final String message;

  @override
  String toString() => 'ThoughtsFailure(message: $message)';
}
