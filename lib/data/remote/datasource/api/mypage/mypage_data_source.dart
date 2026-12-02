import '../../../dto/base_response.dart';
import '../../../dto/mypage/leave_request_dto.dart';
import '../../../dto/mypage/logout_request_dto.dart';
import '../../../dto/mypage/mypage_response_dto.dart';
import '../../../dto/mypage/mypage_summary_response_dto.dart';

abstract class MyPageDataSource {
  Future<BaseResponse<MyPageResponseDto>> getMyPage();

  Future<void> deleteMember(LeaveRequestDto requestDto);

  Future<void> postLogout(LogoutRequestDto requestDto);

  Future<BaseResponse<MyPageSummaryResponseDto>> getMyPageSummary();

  Future<BaseResponse<List<MyRegistrationPreviewDto>>>
  getMyRegistrationsPreview();

  Future<BaseResponse<MyApplicationResponseDto>> getMyApplicationList(
    String filter,
  );

  Future<void> getNicknameValidation(String nickname);

  Future<BaseResponse<MemberProfileResponseDto>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  });
}
