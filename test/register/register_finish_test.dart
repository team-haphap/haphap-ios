import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/register/registration_model.dart';
import 'package:haphap_ios/data/repository/api/register/register_repository.dart';
import 'package:haphap_ios/presentation/register/register_riverpod.dart';
import 'package:haphap_ios/presentation/register/register_side_effect.dart';
import 'package:haphap_ios/presentation/register/type/pass_result_status_button.dart';
import 'package:haphap_ios/presentation/register/type/register_step.dart';

class _FakeRepo implements RegisterRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future.value(const Ok(<Never>[]));
}

void main() {
  // 합격 결과는 인증 승인 전이라 서버가 합격카드를 주지 않는다(Android #141).
  // 그래도 완료 버튼은 상세(상세에서 왔을 때) 또는 홈으로 돌아가야 한다.
  for (final (jobId, expected) in [
    (null, NavigateToHome),
    (7, NavigateToJobDetail),
  ]) {
    test('pass without card finishes to $expected', () async {
      final c = ProviderContainer(
        overrides: [registerRepositoryProvider.overrideWithValue(_FakeRepo())],
      );
      addTearDown(c.dispose);
      final sub = c.listen(registerProvider(jobId), (_, _) {});
      addTearDown(sub.close);
      await Future<void>.delayed(Duration.zero);
      final n = c.read(registerProvider(jobId).notifier);
      n.state = n.state.copyWith(
        step: RegisterStep.complete,
        selectedResult: PassResultStatusButton.pass,
        registrationResult: const RegistrationModel(registrationId: 1),
      );
      n.onFinishClick();
      expect(c.read(registerProvider(jobId)).sideEffect.runtimeType, expected);
    });
  }
}
