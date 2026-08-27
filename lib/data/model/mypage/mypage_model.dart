/// Android `MyPageModel.kt`에 대응.
class MyPageModel {
  const MyPageModel({
    required this.name,
    required this.anonymousName,
    required this.email,
    required this.profileImageUrl,
  });

  final String name;
  final String anonymousName;
  final String email;
  final String profileImageUrl;
}
