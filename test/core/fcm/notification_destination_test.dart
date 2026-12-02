import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/fcm/notification_destination.dart';

void main() {
  test('공고 알림은 공고와 전형을 함께 열고 기존 payload도 읽는다', () {
    final destination = NotificationDestination.fromPayload(
      '{"postingId":42,"stageId":"7"}',
    );
    expect(
      destination,
      isA<PostingNotification>()
          .having((item) => item.postingId, 'postingId', 42)
          .having((item) => item.stageId, 'stageId', 7),
    );
    expect(
      NotificationDestination.fromPayload('42'),
      isA<PostingNotification>(),
    );
  });

  test('인증 알림은 같은 payload의 공고 ID보다 인증 결과를 우선한다', () {
    final approval = NotificationDestination.fromData({
      'postingId': '42',
      'registrationId': '9',
    }, title: '합격 인증 승인');
    final rejection = NotificationDestination.fromPayload(
      '{"type":"PASS_CERTIFICATION_REJECTED","postingId":42,"registrationId":9}',
    );
    expect(
      approval,
      isA<CardNotification>().having(
        (item) => item.registrationId,
        'registrationId',
        9,
      ),
    );
    expect(
      rejection,
      isA<RejectionNotification>().having(
        (item) => item.registrationId,
        'registrationId',
        9,
      ),
    );
  });

  test('유형을 알 수 있는 텍스트가 없어도 등록 ID로 인증 상세를 연다', () {
    expect(
      NotificationDestination.fromData({
        'registrationId': '9',
        'postingId': '42',
        'title': '합격 인증 결과가 나왔어요',
      }),
      isA<CertificationNotification>().having(
        (item) => item.registrationId,
        'registrationId',
        9,
      ),
    );
  });

  test('인증 건 ID가 없거나 payload가 깨졌으면 잘못된 화면을 열지 않는다', () {
    expect(
      NotificationDestination.fromData({'postingId': '42'}, title: '합격 인증 승인'),
      isNull,
    );
    expect(NotificationDestination.fromPayload('{oops'), isNull);
  });
}
