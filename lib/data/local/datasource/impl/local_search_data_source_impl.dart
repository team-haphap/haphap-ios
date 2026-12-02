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
    // 저장된 값이 깨져 있어도 최근 검색어 기능 전체가 막히지 않게 —
    // 읽을 수 없으면 빈 기록으로, 깨진 항목만 빼고 읽는다(다음 저장 때 정리됨).
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return [];
    }
    if (decoded is! List) return [];
    final result = <RecentSearchEntity>[];
    for (final e in decoded) {
      try {
        result.add(RecentSearchEntity.fromJson(e as Map<String, dynamic>));
      } catch (_) {}
    }
    return result;
  }

  Future<void> _writeAll(List<RecentSearchEntity> entities) {
    final raw = jsonEncode(entities.map((e) => e.toJson()).toList());
    return _storage.write(key: _key, value: raw);
  }

  /// 저장·삭제·조회를 한 줄로 세운다 — 빠르게 두 번 검색하거나 저장 중에
  /// 지워도 서로 덮어써서 검색어가 사라지거나 되살아나지 않게(Android Room
  /// `@Transaction`에 대응). 저장 키가 하나라 모든 인스턴스가 공유한다.
  static Future<void> _tail = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() operation) {
    final next = _tail.then((_) => operation());
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  @override
  Future<void> setSearchKeyword(String searchText) => _serialized(() async {
    final current = await _readAll();
    // 다시 검색한 단어는 날짜만 바꿔 맨 위로(기존 id 유지).
    final existing = current.where((e) => e.searchText == searchText);
    final id = existing.isNotEmpty
        ? existing.first.id
        : (current.isEmpty
              ? 1
              : current.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    current.removeWhere((e) => e.searchText == searchText);
    // 새 항목을 맨 앞에 넣는다(같은 밀리초여도 나중 검색이 위).
    current.insert(
      0,
      RecentSearchEntity(
        id: id,
        searchText: searchText,
        searchedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _writeAll(current.take(_maxRecentSearchCount).toList());
  });

  /// 저장 순서가 곧 최신순이다.
  @override
  Future<List<RecentSearchEntity>> getSearchKeyword() => _serialized(_readAll);

  @override
  Future<void> deleteSearchKeyword(int id) => _serialized(() async {
    final current = await _readAll();
    current.removeWhere((e) => e.id == id);
    await _writeAll(current);
  });
}
