enum ThoughtVisibilityType {
  private,
  friends,
  selectedFriends,
  bookClubs,
  public;

  factory ThoughtVisibilityType.fromApi(String? value) {
    switch (value) {
      case 'FRIENDS':
        return ThoughtVisibilityType.friends;
      case 'SELECTED_FRIENDS':
        return ThoughtVisibilityType.selectedFriends;
      case 'BOOK_CLUBS':
        return ThoughtVisibilityType.bookClubs;
      case 'PUBLIC':
        return ThoughtVisibilityType.public;
      default:
        return ThoughtVisibilityType.private;
    }
  }

  String get apiValue {
    switch (this) {
      case ThoughtVisibilityType.private:
        return 'PRIVATE';
      case ThoughtVisibilityType.friends:
        return 'FRIENDS';
      case ThoughtVisibilityType.selectedFriends:
        return 'SELECTED_FRIENDS';
      case ThoughtVisibilityType.bookClubs:
        return 'BOOK_CLUBS';
      case ThoughtVisibilityType.public:
        return 'PUBLIC';
    }
  }

  String get label {
    switch (this) {
      case ThoughtVisibilityType.private:
        return 'Private';
      case ThoughtVisibilityType.friends:
        return 'Friends';
      case ThoughtVisibilityType.selectedFriends:
        return 'Selected readers';
      case ThoughtVisibilityType.bookClubs:
        return 'Book clubs';
      case ThoughtVisibilityType.public:
        return 'Public';
    }
  }

  bool get requiresUserTargets => this == ThoughtVisibilityType.selectedFriends;

  bool get requiresClubTargets => this == ThoughtVisibilityType.bookClubs;
}

enum ThoughtMediaType {
  image,
  voice;

  factory ThoughtMediaType.fromApi(String? value) {
    switch (value) {
      case 'VOICE':
        return ThoughtMediaType.voice;
      default:
        return ThoughtMediaType.image;
    }
  }

  String get apiValue {
    switch (this) {
      case ThoughtMediaType.image:
        return 'IMAGE';
      case ThoughtMediaType.voice:
        return 'VOICE';
    }
  }
}
