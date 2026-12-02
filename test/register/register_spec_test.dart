import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/register/register_dropdown_item_model.dart';
import 'package:haphap_ios/data/model/register/register_model.dart';
import 'package:haphap_ios/data/model/register/register_process_model.dart';
import 'package:haphap_ios/data/model/register/registration_check_type.dart';
import 'package:haphap_ios/data/model/register/registration_model.dart';
import 'package:haphap_ios/data/remote/dto/register/register_request_dto.dart';
import 'package:haphap_ios/data/repository/api/register/register_repository.dart';
import 'package:haphap_ios/presentation/register/model/register_proof_image_model.dart';
import 'package:haphap_ios/presentation/register/register_notifier.dart';
import 'package:haphap_ios/presentation/register/register_riverpod.dart';
import 'package:haphap_ios/presentation/register/register_side_effect.dart';
import 'package:haphap_ios/presentation/register/register_ui_state.dart';
import 'package:haphap_ios/presentation/register/type/notification_channel_type.dart';
import 'package:haphap_ios/presentation/register/type/pass_result_status_button.dart';
import 'package:haphap_ios/presentation/register/type/register_proof_image_error_type.dart';
import 'package:haphap_ios/presentation/register/type/register_result_type.dart';
import 'package:haphap_ios/presentation/register/type/register_step.dart';

class _Repo implements RegisterRepository {
  RegistrationCheckType checkType = RegistrationCheckType.newRegistration;
  bool checkFails = false;
  int checkCalls = 0;
  Completer<Result<RegistrationCheckType>>? checkGate;

  final uploads = <String, Completer<Result<int>>>{};
  RegisterModel? registered;
  int registerCalls = 0;
  Completer<Result<RegistrationModel>>? registerGate;

  final stageGates = <int, Completer<Result<List<RegisterProcessModel>>>>{};

  @override
  Future<Result<List<RegisterDropDownItemModel>>>
  getRegisterPostNames() async => const Ok([
    RegisterDropDownItemModel(id: 1, text: '공고1'),
    RegisterDropDownItemModel(id: 2, text: '공고2'),
  ]);

  @override
  Future<Result<List<RegisterProcessModel>>> getRegisterPostStages(
    int postingId,
  ) {
    final gate = stageGates[postingId];
    if (gate != null) return gate.future;
    return Future.value(
      Ok([RegisterProcessModel(id: postingId * 10, text: '서류')]),
    );
  }

  @override
  Future<Result<RegistrationCheckType>> postCheckRegistration(
    int postingId,
    int stageId,
    RegisterResultType result,
  ) async {
    checkCalls++;
    if (checkGate != null) return checkGate!.future;
    if (checkFails) return Err(Exception('x'));
    return Ok(checkType);
  }

  @override
  Future<Result<int>> postVerificationImage(String path, String fileName) {
    return (uploads[path] = Completer()).future;
  }

  @override
  Future<Result<RegistrationModel>> postRegister(RegisterModel info) {
    registerCalls++;
    registered = info;
    if (registerGate != null) return registerGate!.future;
    return Future.value(const Ok(RegistrationModel(registrationId: 1)));
  }
}

PickedProofImage _img(String name, {int size = 1000, String? path}) =>
    PickedProofImage(path: path ?? '/tmp/$name', name: name, sizeBytes: size);

void main() {
  late _Repo repo;
  late ProviderContainer c;
  late RegisterNotifier n;
  RegisterState s() => c.read(registerProvider(null));

  setUp(() async {
    repo = _Repo();
    c = ProviderContainer(
      overrides: [registerRepositoryProvider.overrideWithValue(repo)],
    );
    c.listen(registerProvider(null), (_, _) {});
    await Future<void>.delayed(Duration.zero);
    n = c.read(registerProvider(null).notifier);
  });
  tearDown(() => c.dispose());

  Future<void> toResult(PassResultStatusButton result) async {
    n.onAnnounceSelected(const RegisterDropDownItemModel(id: 1, text: '공고1'));
    await Future<void>.delayed(Duration.zero);
    n.onProcessSelected(10);
    n.onNextClick();
    n.onResultSelected(result);
  }

  Future<void> toPassProof() async {
    await toResult(PassResultStatusButton.pass);
    n.onNextClick();
    await Future<void>.delayed(Duration.zero);
    n.onDateSelected(DateTime(2024, 1, 1));
    n.onTimeSelected(9, 0);
    n.onChannelToggled(NotificationChannelType.values.first);
    n.onNextClick();
    expect(s().step, RegisterStep.passProof);
  }

  Future<void> finishUpload(String path, [Result<int> r = const Ok(7)]) async {
    repo.uploads[path]!.complete(r);
    await Future<void>.delayed(Duration.zero);
  }

  group('단계 이동', () {
    test('합격 → 날짜 → 합격 인증 → 확인, 뒤로는 역순', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png')]);
      await finishUpload('/tmp/a.png');
      n.onNextClick();
      expect(s().step, RegisterStep.confirm);
      expect(n.onBackClick(), isTrue);
      expect(s().step, RegisterStep.passProof);
      // 이미지는 그대로 유지
      expect(s().uploadedProofImages, hasLength(1));
    });

    test('불합격은 합격 인증 없이 확인으로, 뒤로 가면 날짜', () async {
      await toResult(PassResultStatusButton.failed);
      n.onNextClick();
      await Future<void>.delayed(Duration.zero);
      n.onDateSelected(DateTime(2024, 1, 1));
      n.onTimeSelected(9, 0);
      n.onChannelToggled(NotificationChannelType.values.first);
      n.onNextClick();
      expect(s().step, RegisterStep.confirm);
      n.onBackClick();
      expect(s().step, RegisterStep.contact);
    });

    test('아직 몰라요는 결과에서 바로 확인, 뒤로 가면 결과', () async {
      await toResult(PassResultStatusButton.dontKnow);
      n.onNextClick();
      await Future<void>.delayed(Duration.zero);
      expect(s().step, RegisterStep.confirm);
      n.onBackClick();
      expect(s().step, RegisterStep.result);
    });

    test('첫 단계에서 뒤로 가기는 화면을 닫도록 false', () {
      expect(n.onBackClick(), isFalse);
    });

    test('결과 확인 중복 탭은 한 번만 요청', () async {
      repo.checkGate = Completer();
      await toResult(PassResultStatusButton.failed);
      n.onNextClick();
      n.onNextClick();
      expect(repo.checkCalls, 1);
      repo.checkGate!.complete(const Ok(RegistrationCheckType.newRegistration));
      await Future<void>.delayed(Duration.zero);
      expect(s().step, RegisterStep.contact);
    });

    test('결과 확인 중 결과를 바꾸면 늦은 응답은 무시', () async {
      repo.checkGate = Completer();
      await toResult(PassResultStatusButton.failed);
      n.onNextClick();
      n.onResultSelected(PassResultStatusButton.pass);
      repo.checkGate!.complete(const Ok(RegistrationCheckType.newRegistration));
      await Future<void>.delayed(Duration.zero);
      expect(s().step, RegisterStep.result);
    });

    test('같은 결과 재등록은 선택 해제, 아직 몰라요 이후는 모달', () async {
      repo.checkType = RegistrationCheckType.duplicate;
      await toResult(PassResultStatusButton.failed);
      n.onNextClick();
      await Future<void>.delayed(Duration.zero);
      expect(s().selectedResult, isNull);
      expect(s().step, RegisterStep.result);

      repo.checkType = RegistrationCheckType.confirmRequired;
      n.onResultSelected(PassResultStatusButton.pass);
      n.onNextClick();
      await Future<void>.delayed(Duration.zero);
      expect(s().isChangeModalVisible, isTrue);
      n.onChangeModalConfirmClick();
      expect(s().step, RegisterStep.contact);
    });

    test('늦게 온 이전 공고의 전형 목록은 버린다', () async {
      repo.stageGates[1] = Completer();
      n.onAnnounceSelected(const RegisterDropDownItemModel(id: 1, text: '공고1'));
      n.onAnnounceSelected(const RegisterDropDownItemModel(id: 2, text: '공고2'));
      await Future<void>.delayed(Duration.zero);
      repo.stageGates[1]!.complete(
        const Ok([RegisterProcessModel(id: 99, text: '옛날')]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(s().processList.single.id, 20);
    });
  });

  group('합격 인증 이미지', () {
    test('형식·용량 검사(정확히 10MB는 허용)', () {
      expect(toProofImage(_img('a.heic')).error, isNull);
      expect(toProofImage(_img('a.JPG')).error, isNull);
      expect(
        toProofImage(_img('a.gif')).error,
        RegisterProofImageErrorType.unsupportedFormat,
      );
      expect(
        toProofImage(_img('a.png', size: maxProofImageBytes)).error,
        isNull,
      );
      expect(
        toProofImage(_img('a.png', size: maxProofImageBytes + 1)).error,
        RegisterProofImageErrorType.sizeExceeded,
      );
      expect(
        toProofImage(const PickedProofImage(path: '/x', name: 'x.png')).error,
        RegisterProofImageErrorType.loadFailed,
      );
    });

    test('실패 이미지는 개수에서 빠지고, 다음 버튼은 업로드 끝난 정상 이미지가 있어야', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png'), _img('b.gif')]);
      expect(s().validProofImageCount, 1);
      expect(s().isButtonEnabled, isFalse); // 업로드 중
      await finishUpload('/tmp/a.png');
      expect(s().isButtonEnabled, isTrue);
      expect(repo.uploads.keys, ['/tmp/a.png']); // 실패 항목은 올리지 않음
    });

    test('업로드 실패는 불러오기 실패로 바뀌고 버튼 비활성', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png')]);
      await finishUpload('/tmp/a.png', Err(Exception('503')));
      expect(
        s().proofImages.single.error,
        RegisterProofImageErrorType.loadFailed,
      );
      expect(s().validProofImageCount, 0);
      expect(s().isButtonEnabled, isFalse);
    });

    test('3장을 넘기면 넘친 만큼 버리고 추가 버튼은 토스트만', () async {
      await toPassProof();
      n.onImagesPicked([
        _img('a.png'),
        _img('b.png'),
        _img('c.png'),
        _img('d.png'),
      ]);
      expect(s().proofImages, hasLength(3));
      n.consumeSideEffect();
      n.onAddImageClick();
      expect(s().sideEffect, isNull);
    });

    test('남은 개수만큼 고르기, 실패 3건이면 다시 3장까지', () async {
      await toPassProof();
      n.onAddImageClick();
      expect((s().sideEffect! as OpenImagePicker).maxCount, 3);
      n.consumeSideEffect();
      n.onImagesPicked([_img('a.gif'), _img('b.gif'), _img('c.gif')]);
      expect(s().validProofImageCount, 0);
      n.onAddImageClick();
      expect((s().sideEffect! as OpenImagePicker).maxCount, 3);
      // 새 정상 이미지가 들어오면 목록은 3개를 넘지 않게 오래된 실패부터 뺀다.
      n.onImagesPicked([_img('d.png')]);
      expect(s().proofImages, hasLength(3));
      expect(s().proofImages.first.fileName, 'b.gif');
    });

    test('마지막 정상 이미지는 지울 수 없고 실패 이미지는 지울 수 있다', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png'), _img('b.gif')]);
      n.onRemoveImage('/tmp/a.png');
      expect(s().proofImages, hasLength(2));
      n.onRemoveImage('/tmp/b.gif');
      expect(s().proofImages, hasLength(1));
      n.onImagesPicked([_img('c.png')]);
      n.onRemoveImage('/tmp/a.png');
      expect(s().proofImages.single.fileName, 'c.png');
    });

    test('합격 → 불합격 → 합격이면 이미지를 되살리지 않는다', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png')]);
      await finishUpload('/tmp/a.png');
      n.onBackClick();
      n.onBackClick();
      expect(s().step, RegisterStep.result);
      n.onResultSelected(PassResultStatusButton.failed);
      n.onResultSelected(PassResultStatusButton.pass);
      expect(s().proofImages, isEmpty);
    });

    test('목록이 비워진 뒤 도착한 업로드 응답은 무시', () async {
      await toPassProof();
      n.onImagesPicked([_img('a.png')]);
      n.onBackClick();
      n.onBackClick();
      n.onResultSelected(PassResultStatusButton.failed);
      await finishUpload('/tmp/a.png');
      expect(s().proofImages, isEmpty);
    });
  });

  group('등록', () {
    Future<void> toConfirm() async {
      await toPassProof();
      n.onImagesPicked([_img('a.png'), _img('b.png'), _img('c.gif')]);
      await finishUpload('/tmp/a.png', const Ok(11));
      await finishUpload('/tmp/b.png', const Ok(12));
      n.onNextClick();
      expect(s().step, RegisterStep.confirm);
    }

    test('필수 동의 전엔 비활성, 등록 시 업로드된 이미지 id만 보낸다', () async {
      await toConfirm();
      expect(s().isButtonEnabled, isFalse);
      n.onNextClick();
      expect(repo.registerCalls, 0);
      n.onTermAgreeToggled(true);
      n.onAlarmAgreeToggled(true);
      n.onNextClick();
      await Future<void>.delayed(Duration.zero);
      expect(repo.registered!.verificationImageIds, [11, 12]);
      expect(repo.registered!.alarmEnabled, isTrue);
      expect(s().step, RegisterStep.complete);
    });

    test('등록 중 중복 탭·뒤로 가기 막기, 실패하면 확인 화면에 그대로', () async {
      await toConfirm();
      n.onTermAgreeToggled(true);
      repo.registerGate = Completer();
      n.onNextClick();
      n.onNextClick();
      expect(repo.registerCalls, 1);
      expect(n.onBackClick(), isTrue);
      expect(s().step, RegisterStep.confirm);
      repo.registerGate!.complete(Err(Exception('409')));
      await Future<void>.delayed(Duration.zero);
      expect(s().step, RegisterStep.confirm);
      expect(s().registerUiState, isA<RegisterUiStateFailure>());
      expect(s().registerInfo.anonymous, isTrue);
      expect(s().isButtonEnabled, isTrue);
    });

    test('합격이 아니면 이미지 id를 보내지 않는다(요청 DTO)', () {
      const dto = RegisterRequestDto(
        postingId: 1,
        stageId: 2,
        result: 'FAIL',
        anonymous: true,
        alarmEnabled: false,
      );
      expect(dto.toJson()['verificationImageIds'], isNull);
    });
  });
}
