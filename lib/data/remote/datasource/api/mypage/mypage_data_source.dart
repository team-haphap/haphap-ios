import '../../../dto/base_response.dart';
import '../../../dto/mypage/leave_request_dto.dart';
import '../../../dto/mypage/logout_request_dto.dart';
import '../../../dto/mypage/mypage_response_dto.dart';

abstract class MyPageDataSource {
  Future<BaseResponse<MyPageResponseDto>> getMyPage();

  Future<void> deleteMember(LeaveRequestDto requestDto);

  Future<void> postLogout(LogoutRequestDto requestDto);
}
