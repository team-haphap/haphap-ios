import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_riverpod.dart';
import '../../data/remote/datasource/api/home/home_data_source.dart';
import '../../data/remote/datasource/impl/home/home_data_source_impl.dart';
import '../../data/remote/service/home_service.dart';
import '../../data/repository/api/home/home_repository.dart';
import '../../data/repository/impl/home/home_repository_impl.dart';
import 'home_notifier.dart';

final _homeServiceProvider = Provider(
  (ref) => HomeService(ref.read(dioProvider)),
);

final _homeDataSourceProvider = Provider<HomeDataSource>(
  (ref) => HomeDataSourceImpl(ref.read(_homeServiceProvider)),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.read(_homeDataSourceProvider)),
);

// 로그인 세션의 ProviderScope가 교체될 때까지 사용자 목록 캐시를 유지한다.
final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);
