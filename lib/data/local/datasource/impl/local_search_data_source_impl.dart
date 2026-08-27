import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../model/recent_search_entity.dart';
import '../api/local_search_data_source.dart';

/// Android `RecentSearchDao.kt`(Room)에 대응. Room 대신 [FlutterSecureStorage]에
/// JSON으로 직렬화해 저장한다(`LocalTokenDataSourceImpl`과 같은 의도적 대체).
class LocalSearchDataSourceImpl implements LocalSearchDataSource {
  const LocalSearchDataSourceImpl(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'recent_search';
  static const _maxRecentSearchCount = 5;

  Future<List<RecentSearchEntity>> _readAll() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => RecentSearchEntity.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeAll(List<RecentSearchEntity> entities) {
    final raw = jsonEncode(entities.map((e) => e.toJson()).toList());
    return _storage.write(key: _key, value: raw);
  }

  @override
  Future<void> setSearchKeyword(String searchText) async {
    final current = await _readAll();
    current.removeWhere((e) => e.searchText == searchText);

    final nextId = current.isEmpty
        ? 1
        : current.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    current.add(
      RecentSearchEntity(
        id: nextId,
        searchText: searchText,
        searchedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    current.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    await _writeAll(current.take(_maxRecentSearchCount).toList());
  }

  @override
  Future<List<RecentSearchEntity>> getSearchKeyword() async {
    final entities = await _readAll();
    entities.sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    return entities;
  }

  @override
  Future<void> deleteSearchKeyword(int id) async {
    final current = await _readAll();
    current.removeWhere((e) => e.id == id);
    await _writeAll(current);
  }
}
