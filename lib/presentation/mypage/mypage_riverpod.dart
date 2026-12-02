import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fcm/fcm_riverpod.dart';
import '../../core/network/network_riverpod.dart';
import '../../data/remote/datasource/api/mypage/mypage_data_source.dart';
import '../../data/remote/datasource/impl/mypage/mypage_data_source_impl.dart';
import '../../data/remote/datasource/impl/passcard/pass_card_data_source_impl.dart';
import '../../data/remote/datasource/impl/passcertification/pass_certification_data_source_impl.dart';
import '../../data/remote/datasource/impl/scrap/scrap_data_source_impl.dart';
import '../../data/remote/service/mypage_service.dart';
import '../../data/remote/service/pass_card_service.dart';
import '../../data/remote/service/pass_certification_service.dart';
import '../../data/remote/service/scrap_service.dart';
import '../../data/repository/api/mypage/mypage_repository.dart';
import '../../data/repository/api/passcard/pass_card_repository.dart';
import '../../data/repository/api/passcertification/pass_certification_repository.dart';
import '../../data/repository/api/scrap/scrap_repository.dart';
import '../../data/repository/impl/mypage/mypage_repository_impl.dart';
import '../../data/repository/impl/passcard/pass_card_repository_impl.dart';
import '../../data/repository/impl/passcertification/pass_certification_repository_impl.dart';
import '../../data/repository/impl/scrap/scrap_repository_impl.dart';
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

final scrapRepositoryProvider = Provider<ScrapRepository>(
  (ref) => ScrapRepositoryImpl(
    ScrapDataSourceImpl(ScrapService(ref.read(dioProvider))),
  ),
);

final passCardRepositoryProvider = Provider<PassCardRepository>(
  (ref) => PassCardRepositoryImpl(
    PassCardDataSourceImpl(PassCardService(ref.read(dioProvider))),
  ),
);

final passCertificationRepositoryProvider =
    Provider<PassCertificationRepository>(
      (ref) => PassCertificationRepositoryImpl(
        PassCertificationDataSourceImpl(
          PassCertificationService(ref.read(dioProvider)),
        ),
      ),
    );

final myPageProvider =
    NotifierProvider.autoDispose<MyPageNotifier, MyPageState>(
      MyPageNotifier.new,
    );
