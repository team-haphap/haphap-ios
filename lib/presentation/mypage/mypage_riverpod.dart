import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fcm/fcm_riverpod.dart';
import '../../core/network/network_riverpod.dart';
import '../../data/remote/datasource/api/mypage/mypage_data_source.dart';
import '../../data/remote/datasource/impl/mypage/mypage_data_source_impl.dart';
import '../../data/remote/service/mypage_service.dart';
import '../../data/repository/api/mypage/mypage_repository.dart';
import '../../data/repository/impl/mypage/mypage_repository_impl.dart';
import 'mypage_notifier.dart';

final _myPageServiceProvider = Provider(
  (ref) => MyPageService(ref.read(dioProvider)),
);

final _myPageDataSourceProvider = Provider<MyPageDataSource>(
  (ref) => MyPageDataSourceImpl(ref.read(_myPageServiceProvider)),
);

final myPageRepositoryProvider = Provider<MyPageRepository>(
  (ref) => MyPageRepositoryImpl(
    ref.read(_myPageDataSourceProvider),
    ref.read(localTokenDataSourceProvider),
    ref.read(firebaseMessagingManagerProvider).getInstallationId,
  ),
);

final myPageProvider =
    NotifierProvider.autoDispose<MyPageNotifier, MyPageState>(
      MyPageNotifier.new,
    );
