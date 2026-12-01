import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../local/datasource/api/local_search_data_source.dart';
import '../../../mapper/search/search_mapper.dart';
import '../../../model/search/recent_search_item_model.dart';
import '../../../model/search/popular_keyword_item_model.dart';
import '../../../model/search/search_result_item_model.dart';
import '../../../model/search/searching_model.dart';
import '../../../remote/datasource/api/search/search_data_source.dart';
import '../../api/search/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  const SearchRepositoryImpl(this._localDataSource, this._remoteDataSource);

  final LocalSearchDataSource _localDataSource;
  final SearchDataSource _remoteDataSource;

  @override
  Future<Result<void>> saveRecentSearchItem(String searchText) {
    return runCatchingAsync(
      () => _localDataSource.setSearchKeyword(searchText),
    );
  }

  @override
  Future<Result<List<RecentSearchItemModel>>> getRecentSearchItem() {
    return runCatchingAsync(() async {
      final entities = await _localDataSource.getSearchKeyword();
      return entities.map((e) => e.toModel()).toList();
    });
  }

  @override
  Future<Result<void>> deleteRecentSearchItem(int id) {
    return runCatchingAsync(() => _localDataSource.deleteSearchKeyword(id));
  }

  @override
  Future<Result<List<PopularKeywordItemModel>>> getPopularKeywordList() {
    return runCatchingAsync(() async {
      final response = await _remoteDataSource.getPopularKeywordList();
      return response.checkData().toModel();
    });
  }

  @override
  Future<Result<void>> postSearchExecution(String keyword) {
    return runCatchingAsync(
      () => _remoteDataSource.postSearchExecution(keyword),
    );
  }

  @override
  Future<Result<SearchingModel>> getSearchingList(String? q) {
    return runCatchingAsync(() async {
      final response = await _remoteDataSource.getSearchingList(q);
      return response.checkData().toModel();
    });
  }

  @override
  Future<Result<SearchResultPageModel>> getSearchResultList({
    String? q,
    List<String>? category,
    int? page,
    int? size,
  }) {
    return runCatchingAsync(() async {
      final response = await _remoteDataSource.getSearchResultList(
        q: q,
        category: category,
        page: page,
        size: size,
      );
      return response.checkData().toModel();
    });
  }
}
