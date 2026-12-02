import '../../../../core/util/result.dart';
import '../../../model/myapplication/my_application_model.dart';
import '../../../model/mypage/mypage_model.dart';
import '../../../model/mypage/mypage_summary_model.dart';

abstract class MyPageRepository {
  Future<Result<MyPageModel>> getMyPage();

  Future<Result<void>> deleteMember(String reason, String? etcReason);

  Future<Result<void>> postLogout();

  Future<Result<MyPageSummaryModel>> getMyPageSummary();

  Future<Result<List<MyRecentApplicationModel>>> getMyRegistrationsPreview();

  Future<Result<MyApplicationListModel>> getMyApplicationList(
    MyApplicationFilter filter,
  );

  /// 현재 프로필 (닉네임은 "익명의 "를 뺀 부분).
  Future<Result<MyPageProfileModel>> getProfile();

  Future<Result<NicknameValidationResult>> getNicknameValidation(
    String nickname,
  );

  /// 바뀐 항목만 보낸다. 결과는 저장된 프로필.
  Future<Result<MyPageProfileModel>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  });
}
