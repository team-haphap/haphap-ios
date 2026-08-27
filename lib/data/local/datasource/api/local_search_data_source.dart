import '../../model/recent_search_entity.dart';

abstract class LocalSearchDataSource {
  Future<void> setSearchKeyword(String searchText);

  /// 최근 검색순(내림차순).
  Future<List<RecentSearchEntity>> getSearchKeyword();

  Future<void> deleteSearchKeyword(int id);
}
