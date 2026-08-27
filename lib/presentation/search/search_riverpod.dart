import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_riverpod.dart';
import '../../data/local/datasource/api/local_search_data_source.dart';
import '../../data/local/datasource/impl/local_search_data_source_impl.dart';
import '../../data/remote/datasource/api/search/search_data_source.dart';
import '../../data/remote/datasource/impl/search/search_data_source_impl.dart';
import '../../data/remote/service/search_service.dart';
import '../../data/repository/api/search/search_repository.dart';
import '../../data/repository/impl/search/search_repository_impl.dart';
import 'search_notifier.dart';

final _searchServiceProvider = Provider(
  (ref) => SearchService(ref.read(dioProvider)),
);

final _localSearchDataSourceProvider = Provider<LocalSearchDataSource>(
  (ref) => LocalSearchDataSourceImpl(ref.read(secureStorageProvider)),
);

final _searchDataSourceProvider = Provider<SearchDataSource>(
  (ref) => SearchDataSourceImpl(ref.read(_searchServiceProvider)),
);

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepositoryImpl(
    ref.read(_localSearchDataSourceProvider),
    ref.read(_searchDataSourceProvider),
  ),
);

final searchProvider =
    AutoDisposeNotifierProvider<SearchNotifier, SearchState>(
      SearchNotifier.new,
    );
