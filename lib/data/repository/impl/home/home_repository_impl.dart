import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/home/home_mapper.dart';
import '../../../model/home/home_banner_model.dart';
import '../../../model/home/my_application_card_model.dart';
import '../../../model/home/popular_job_card_model.dart';
import '../../../model/home/recent_job_card_model.dart';
import '../../../remote/datasource/api/home/home_data_source.dart';
import '../../api/home/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._dataSource);

  final HomeDataSource _dataSource;

  @override
  Future<Result<List<HomeBannerModel>>> getBannerList() {
    return runCatchingAsync(() async {
      final response = await _dataSource.getBannerList();
      final banners = List.of(response.checkData().banners)
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return banners.map((e) => e.toModel()).toList();
    });
  }

  @override
  Future<Result<List<RecentJobCardModel>>> getRecentViews() {
    return runCatchingAsync(() async {
      final response = await _dataSource.getRecentViews();
      return response.checkData().views.map((e) => e.toModel()).toList();
    });
  }

  @override
  Future<Result<List<PopularJobCardModel>>> getPopularPostings(
    List<String>? category,
  ) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getPopularPostings(category);
      return response.checkData().views.map((e) => e.toModel()).toList();
    });
  }

  @override
  Future<Result<List<MyApplicationCardModel>>> getMyApplications() {
    return runCatchingAsync(() async {
      final response = await _dataSource.getMyApplications();
      return response.checkData().applications.map((e) => e.toModel()).toList();
    });
  }
}
