import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_riverpod.dart';
import '../../../core/util/result.dart';
import '../../../data/model/account/account_model.dart';
import '../../../data/remote/service/mypage_service.dart';
import '../../../data/repository/api/account/account_repository.dart';
import '../../../data/repository/impl/account/account_repository_impl.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepositoryImpl(MyPageService(ref.read(dioProvider))),
);

final accountProvider = FutureProvider.autoDispose<AccountModel>((ref) async {
  final result = await ref.read(accountRepositoryProvider).getAccount();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final error) => throw error,
  };
});
