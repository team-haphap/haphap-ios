/// Android `JobParticipantModel.kt`에 대응.
class JobParticipantModel {
  const JobParticipantModel({
    this.registeredCount = 0,
    this.profileImages = const [],
    this.additionalParticipantCount = 0,
  });

  final int registeredCount;
  final List<String> profileImages;
  final int additionalParticipantCount;
}
