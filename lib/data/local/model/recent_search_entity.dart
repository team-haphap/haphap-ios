/// Android `RecentSearchEntity.kt`(Room)에 대응 — 로컬에 저장되는 원본 레코드.
class RecentSearchEntity {
  const RecentSearchEntity({
    required this.id,
    required this.searchText,
    required this.searchedAt,
  });

  factory RecentSearchEntity.fromJson(Map<String, dynamic> json) {
    return RecentSearchEntity(
      id: json['id'] as int,
      searchText: json['searchText'] as String,
      searchedAt: json['searchedAt'] as int,
    );
  }

  final int id;
  final String searchText;

  /// epoch millis.
  final int searchedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'searchText': searchText,
    'searchedAt': searchedAt,
  };
}
