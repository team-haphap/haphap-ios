import '../../../../remote/service/home_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/home/home_banner_response_dto.dart';
import '../../../dto/home/home_my_applications_response_dto.dart';
import '../../../dto/home/home_popular_response_dto.dart';
import '../../../dto/home/home_recent_response_dto.dart';
import '../../api/home/home_data_source.dart';

class HomeDataSourceImpl implements HomeDataSource {
  const HomeDataSourceImpl(this._homeService);

  final HomeService _homeService;

  @override
  Future<BaseResponse<HomeBannerListDto>> getBannerList() {
    return _homeService.getBannerList();
  }

  @override
  Future<BaseResponse<HomeRecentResponseDto>> getRecentViews() {
    return _homeService.getRecentViews();
  }

  @override
  Future<BaseResponse<HomePopularResponseDto>> getPopularPostings(
    List<String>? category,
  ) {
    return _homeService.getPopularPostings(category);
  }

  @override
  Future<BaseResponse<HomeMyApplicationsResponseDto>> getMyApplications() {
    return _homeService.getMyApplications();
  }
}
