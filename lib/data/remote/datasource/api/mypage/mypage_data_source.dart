import '../../../dto/base_response.dart';
import '../../../dto/mypage/mypage_response_dto.dart';

abstract class MyPageDataSource {
  Future<BaseResponse<MyPageResponseDto>> getMyPage();
}
