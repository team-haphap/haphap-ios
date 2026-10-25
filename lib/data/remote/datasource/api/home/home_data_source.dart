import '../../../dto/base_response.dart';
import '../../../dto/home/home_banner_response_dto.dart';
import '../../../dto/home/home_my_applications_response_dto.dart';
import '../../../dto/home/home_popular_response_dto.dart';
import '../../../dto/home/home_recent_response_dto.dart';

abstract class HomeDataSource {
  Future<BaseResponse<HomeBannerListDto>> getBannerList();

  Future<BaseResponse<HomeRecentResponseDto>> getRecentViews();

  Future<BaseResponse<HomePopularResponseDto>> getPopularPostings(
    List<String>? category,
  );

  Future<BaseResponse<HomeMyApplicationsResponseDto>> getMyApplications();
}
