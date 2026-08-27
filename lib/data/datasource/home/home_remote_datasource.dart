import '../../../domain/entity/home/job_category.dart';
import '../../mapper/home/home_mapper.dart';
import '../../model/home/home_banner_model.dart';
import '../../model/home/home_summary_model.dart';
import '../../model/home/recent_result_job_model.dart';
import '../../model/home/today_expected_job_model.dart';
import '../../remote/service/home_service.dart';

abstract class HomeRemoteDataSource {
  Future<HomeSummaryModel> getSummary();

  Future<List<HomeBannerModel>> getBanners();

  Future<List<RecentResultJobModel>> getRecentResultJobs({
    Set<JobCategory> categories = const {},
  });

  Future<List<TodayExpectedJobModel>> getTodayExpectedJobs();
}

/// Android `HomeDataSourceImpl.kt` + `HomeRepositoryImpl.kt`의 매핑 부분에 대응
/// (이 프로젝트는 datasource 계층이 이미 Model을 반환하도록 합쳐져 있다).
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._homeService);

  final HomeService _homeService;

  @override
  Future<HomeSummaryModel> getSummary() async {
    final response = await _homeService.getCountCard();
    return response.checkData().toModel();
  }

  @override
  Future<List<HomeBannerModel>> getBanners() async {
    final response = await _homeService.getBannerList();
    final banners = List.of(response.checkData().banners)
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return banners.map((e) => e.toModel()).toList();
  }

  @override
  Future<List<RecentResultJobModel>> getRecentResultJobs({
    Set<JobCategory> categories = const {},
  }) async {
    final category = categories.isEmpty
        ? null
        : categories.map((c) => c.label).toList();
    final response = await _homeService.getRecentPostings(category);
    return response.checkData().postings.map((e) => e.toModel()).toList();
  }

  @override
  Future<List<TodayExpectedJobModel>> getTodayExpectedJobs() async {
    final response = await _homeService.getAnnouncements();
    return response.checkData().postings.map((e) => e.toModel()).toList();
  }
}
