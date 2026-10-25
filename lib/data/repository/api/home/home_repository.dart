import '../../../../core/util/result.dart';
import '../../../model/home/home_banner_model.dart';
import '../../../model/home/my_application_card_model.dart';
import '../../../model/home/popular_job_card_model.dart';
import '../../../model/home/recent_job_card_model.dart';

abstract class HomeRepository {
  Future<Result<List<HomeBannerModel>>> getBannerList();

  Future<Result<List<RecentJobCardModel>>> getRecentViews();

  /// [category]가 null이면 전체 카테고리를 의미한다.
  Future<Result<List<PopularJobCardModel>>> getPopularPostings(
    List<String>? category,
  );

  Future<Result<List<MyApplicationCardModel>>> getMyApplications();
}
