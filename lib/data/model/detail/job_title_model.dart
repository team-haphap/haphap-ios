/// Android `JobTitleModel.kt`에 대응.
class JobTitleModel {
  const JobTitleModel({
    this.companyName = '',
    this.postingTitle = '',
    this.keywords = const [],
    this.currentState = '',
  });

  final String companyName;
  final String postingTitle;

  /// `[category, location, position]` 순서 고정.
  final List<String> keywords;
  final String currentState;
}
