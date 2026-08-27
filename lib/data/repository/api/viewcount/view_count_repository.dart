import '../../../../core/util/result.dart';

/// Android `ViewCountRepository.kt`에 대응. 화면 진입 시 조회수를 기록하는
/// fire-and-forget 호출이라 DataSource 계층 없이 Service를 바로 감싼다.
abstract class ViewCountRepository {
  Future<Result<void>> patchViewCount(int postingId);

  Future<Result<void>> patchRecordView(int postingId);
}
