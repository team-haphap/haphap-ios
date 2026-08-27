/// Android `JobResultModel.kt`에 대응.
class JobResultModel {
  const JobResultModel({
    this.passCount = 0,
    this.failCount = 0,
    this.pendingCount = 0,
  });

  final int passCount;
  final int failCount;
  final int pendingCount;
}
