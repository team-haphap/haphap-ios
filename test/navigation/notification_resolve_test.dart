import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/fcm/notification_destination.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/passcard/pass_card_model.dart';
import 'package:haphap_ios/data/model/passcertification/pass_certification_model.dart';
import 'package:haphap_ios/data/repository/api/passcard/pass_card_repository.dart';
import 'package:haphap_ios/presentation/mypage/mypage_riverpod.dart';
import 'package:haphap_ios/presentation/navigation/navigation_page.dart';

import '../mypage/mypage_fakes.dart';

class _Cards implements PassCardRepository {
  _Cards(this.approved);
  final Set<int> approved;

  @override
  Future<Result<PassCardDetailModel>> getPassCardDetail(int id) async =>
      approved.contains(id)
      ? Ok(
          PassCardDetailModel(
            id: id,
            userName: '',
            companyName: '',
            recruitName: '',
            logoUrl: '',
            backgroundImageUrl: '',
            stageName: '',
            stages: const [],
          ),
        )
      : Err(Exception('404 PASS_CARD_NOT_FOUND'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  ProviderContainer container({
    List<int> rejected = const [],
    Set<int> approved = const {},
  }) {
    final cert = FakePassCertificationRepository()
      ..rejected = Ok([
        for (final id in rejected)
          PassCertificationModel(
            id: id,
            imageUrl: '',
            companyName: '',
            stageName: '',
            title: '',
          ),
      ]);
    final c = ProviderContainer(
      overrides: [
        passCertificationRepositoryProvider.overrideWithValue(cert),
        passCardRepositoryProvider.overrideWithValue(_Cards(approved)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('재제출할 반려 건이면 반려 화면', () async {
    final d = await resolveCertificationNotification(
      container(rejected: [5]),
      5,
    );
    expect(d, isA<RejectionNotification>());
  });

  test('승인된 건이면 합격카드', () async {
    final d = await resolveCertificationNotification(
      container(approved: {5}),
      5,
    );
    expect(d, isA<CardNotification>());
  });

  test('둘 다 아니면 이동하지 않음', () async {
    expect(await resolveCertificationNotification(container(), 5), isNull);
  });
}
