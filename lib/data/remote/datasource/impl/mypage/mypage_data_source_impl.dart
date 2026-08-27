import '../../../../remote/service/mypage_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/mypage/mypage_response_dto.dart';
import '../../api/mypage/mypage_data_source.dart';

class MyPageDataSourceImpl implements MyPageDataSource {
  const MyPageDataSourceImpl(this._myPageService);

  final MyPageService _myPageService;

  @override
  Future<BaseResponse<MyPageResponseDto>> getMyPage() {
    return _myPageService.getMyPage();
  }
}
