import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/mapper/mypage/mypage_summary_mapper.dart';
import 'package:haphap_ios/data/mapper/passcertification/pass_certification_mapper.dart';
import 'package:haphap_ios/data/model/myapplication/my_application_model.dart';
import 'package:haphap_ios/data/model/mypage/mypage_summary_model.dart';
import 'package:haphap_ios/data/remote/dto/mypage/mypage_summary_response_dto.dart';
import 'package:haphap_ios/data/remote/dto/passcertification/verification_summary_response_dto.dart';
import 'package:haphap_ios/data/repository/api/register/register_repository.dart';
import 'package:haphap_ios/presentation/myapplication/my_application_notifier.dart';
import 'package:haphap_ios/presentation/mypage/mypage_riverpod.dart';
import 'package:haphap_ios/presentation/mypage/profile/profile_notifier.dart';
import 'package:haphap_ios/presentation/mypage/widgets/mypage_profile_section.dart';
import 'package:haphap_ios/presentation/passcertification/detail/pass_certification_detail_notifier.dart';
import 'package:haphap_ios/presentation/register/model/register_proof_image_model.dart';
import 'package:haphap_ios/presentation/register/register_riverpod.dart';
import 'package:haphap_ios/presentation/scrap/scrap_list_notifier.dart';
import 'package:haphap_ios/presentation/scrap/scrap_sync.dart';

import 'mypage_fakes.dart';

class _UploadRepo implements RegisterRepository {
  final uploads = <String, Completer<Result<int>>>{};

  @override
  Future<Result<int>> postVerificationImage(String path, String fileName) =>
      (uploads[path] = Completer()).future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('데이터 변환', () {
    test('반려 목록: 재제출 가능한 건만, 반려 시각 오래된 순', () {
      final dto = VerificationSummaryResponseDto.fromJson({
        'items': [
          {
            'registrationId': 1,
            'resubmittable': true,
            'resolvedAt': '2026-11-12T10:30:00',
          },
          {
            'registrationId': 2,
            'resubmittable': false,
            'resolvedAt': '2026-11-01T10:30:00',
          },
          {
            'registrationId': 3,
            'resubmittable': true,
            'resolvedAt': '2026-11-02T10:30:00',
          },
        ],
      });
      expect(dto.toRejectedModels().map((e) => e.id), [3, 1]);
    });

    test('반려 상세: 제출일은 yyyy.MM.dd. 형식', () {
      final dto = VerificationItemResponseDto.fromJson({
        'registrationId': 1,
        'submittedAt': '2026-10-15T09:00:00',
      });
      expect(dto.toDetailModel().submittedDate, '2026.10.15.');
    });

    test('내 지원 내역: 현재 전형이 없거나 "마감"이면 마감 칩', () {
      final model = MyApplicationResponseDto.fromJson({
        'counts': {'inProgressCount': 1, 'allClosedCount': 2},
        'registrations': [
          {'postingId': 1, 'currentState': '1차 면접', 'myResult': '서류 합격'},
          {'postingId': 2, 'currentState': '마감', 'myResult': '서류 불합격'},
          {'postingId': 3, 'currentState': null, 'myResult': '서류 합격'},
        ],
      }).toModel();
      expect(model.applicationList.map((e) => e.isClosed), [false, true, true]);
      expect(model.applicationList.last.currentStage, '마감');
      expect(model.closedCount, 2);
    });

    test('마이페이지 요약: 프로필 이미지가 null이어도 깨지지 않는다', () {
      final model = MyPageSummaryResponseDto.fromJson({
        'member': {
          'nickname': '익명의 조르디',
          'profileImageUrl': null,
          'point': 1300,
        },
        'passCertification': {'rejectedCount': 2, 'approvedCount': 3},
        'hasUpcomingAnnouncement': true,
        'recentPassCardIds': [42, 37],
      }).toModel();
      expect(model.profileImageUrl, '');
      expect(model.recentPassCardIds, [42, 37]);
      expect(formatPoint(model.point), '1,300');
    });

    test('지원 미리보기 날짜는 yyyy.MM.dd', () {
      final model = MyRegistrationPreviewDto.fromJson({
        'postingId': 1,
        'appliedAt': '2026-11-01T14:30:00',
      }).toModel();
      expect(model.appliedDate, '2026.11.01');
    });

    test('"익명의 " 접두어를 뺀다', () {
      expect(removeAnonymousPrefix('익명의 김합합'), '김합합');
      expect(removeAnonymousPrefix('김합합'), '김합합');
    });
  });

  group('내 지원 내역 필터', () {
    const all = MyApplicationFilterType.all;
    const inProgress = MyApplicationFilterType.inProgress;
    const closed = MyApplicationFilterType.closed;

    test('칩 정책', () {
      const s = MyApplicationState();
      expect(s.toggled(inProgress), {inProgress});
      const one = MyApplicationState(selectedFilters: {inProgress});
      // 하나뿐인 칩은 해제되지 않는다.
      expect(one.toggled(inProgress), {inProgress});
      // 둘 다 고르면 전체로.
      expect(one.toggled(closed), {all});
      expect(one.toggled(all), {all});
      expect(s.toggled(all), {all});
    });

    test('개수 표시와 조회 조건', () {
      const s = MyApplicationState(
        selectedFilters: {closed},
        inProgressCount: 0,
        closedCount: 12,
      );
      expect(s.filterLabel(inProgress), '전형 진행중 0');
      expect(s.filterLabel(closed), '모든 전형 마감 12');
      expect(s.queryFilter, MyApplicationFilter.closed);
    });

    test('필터를 바꾸면 새 목록이 올 때까지 이전 목록을 숨긴다', () async {
      final repo = FakeMyPageRepository();
      final c = ProviderContainer(
        overrides: [myPageRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.listen(myApplicationProvider, (_, _) {});
      await _flush();
      repo.applicationGates[0].complete(
        const Ok(
          MyApplicationListModel(
            inProgressCount: 1,
            closedCount: 1,
            applicationList: [],
          ),
        ),
      );
      await _flush();
      expect(c.read(myApplicationProvider).isListReady, isTrue);
      c.read(myApplicationProvider.notifier).onFilterClick(closed);
      expect(c.read(myApplicationProvider).isListReady, isFalse);
      await _flush();
      repo.applicationGates[1].complete(
        const Ok(
          MyApplicationListModel(
            inProgressCount: 1,
            closedCount: 1,
            applicationList: [],
          ),
        ),
      );
      await _flush();
      expect(c.read(myApplicationProvider).isListReady, isTrue);
    });

    test('늦게 온 이전 조건의 응답은 버린다', () async {
      final repo = FakeMyPageRepository();
      final c = ProviderContainer(
        overrides: [myPageRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      c.listen(myApplicationProvider, (_, _) {});
      await _flush();
      c.read(myApplicationProvider.notifier).onFilterClick(inProgress);
      await _flush();
      expect(repo.applicationRequests, [
        MyApplicationFilter.all,
        MyApplicationFilter.inProgress,
      ]);

      repo.applicationGates[1].complete(
        const Ok(
          MyApplicationListModel(
            inProgressCount: 1,
            closedCount: 0,
            applicationList: [],
          ),
        ),
      );
      await _flush();
      repo.applicationGates[0].complete(
        const Ok(
          MyApplicationListModel(
            inProgressCount: 9,
            closedCount: 9,
            applicationList: [],
          ),
        ),
      );
      await _flush();
      expect(c.read(myApplicationProvider).inProgressCount, 1);
      expect(c.read(myApplicationProvider).isEmpty, isTrue);
    });
  });

  group('프로필 수정', () {
    late FakeMyPageRepository repo;
    late ProviderContainer c;
    ProfileNotifier notifier() => c.read(profileProvider.notifier);
    ProfileState state() => c.read(profileProvider);

    setUp(() async {
      repo = FakeMyPageRepository();
      c = ProviderContainer(
        overrides: [myPageRepositoryProvider.overrideWithValue(repo)],
      );
      c.listen(profileProvider, (_, _) {});
      await _flush();
    });
    tearDown(() => c.dispose());

    test('처음에는 저장 비활성, 같은 닉네임 재입력도 비활성', () {
      expect(state().nickname, '김합합');
      expect(state().isSaveEnabled, isFalse);
      notifier().onNicknameChanged('김합');
      notifier().onNicknameChanged('김합합');
      expect(state().isSaveEnabled, isFalse);
      expect(state().nicknameStatus, ProfileNicknameStatus.normal);
    });

    test('형식 오류 문구', () {
      notifier().onNicknameChanged('김 합');
      expect(state().nicknameStatus.message, '한글, 영문, 숫자만 사용할 수 있어요.');
      notifier().onNicknameChanged('김');
      expect(state().nicknameStatus.message, '2자 이상 입력해주세요.');
      notifier().onNicknameTooLong();
      expect(state().nicknameStatus.message, '5자 이내로 입력해주세요.');
      // 조합 중인 자음은 오류가 아니지만 저장은 막힌다.
      notifier().onNicknameChanged('김합ㅎ', isComposing: true);
      expect(state().nicknameStatus, ProfileNicknameStatus.normal);
      expect(state().isSaveEnabled, isFalse);
    });

    test('중복 확인 통과 후에만 저장 활성, 중복이면 빨간 문구', () async {
      notifier().onNicknameChanged('판다');
      expect(state().isSaveEnabled, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 550));
      repo.validations['판다']!.complete(
        const Ok(NicknameValidationResult.available),
      );
      await _flush();
      expect(state().isSaveEnabled, isTrue);

      notifier().onNicknameChanged('조르디');
      await Future<void>.delayed(const Duration(milliseconds: 550));
      repo.validations['조르디']!.complete(
        const Ok(NicknameValidationResult.duplicated),
      );
      await _flush();
      expect(state().nicknameStatus.message, '다른 사용자가 사용중인 닉네임이에요.');
      expect(state().isSaveEnabled, isFalse);
    });

    test('입력이 바뀐 뒤 도착한 옛 중복 확인 결과는 무시', () async {
      notifier().onNicknameChanged('판다');
      await Future<void>.delayed(const Duration(milliseconds: 550));
      notifier().onNicknameChanged('판다2');
      repo.validations['판다']!.complete(
        const Ok(NicknameValidationResult.duplicated),
      );
      await _flush();
      expect(state().nicknameStatus, ProfileNicknameStatus.normal);
    });

    test('가나→다라→가나로 돌아와도 첫 번째 확인 결과는 버린다', () async {
      notifier().onNicknameChanged('판다');
      await Future<void>.delayed(const Duration(milliseconds: 550));
      final first = repo.validations['판다']!;
      notifier().onNicknameChanged('조르디');
      notifier().onNicknameChanged('판다');
      first.complete(const Ok(NicknameValidationResult.available));
      await _flush();
      expect(state().isSaveEnabled, isFalse);
    });

    test('조합이 끝난 자음만 있는 닉네임은 금지 문자 문구', () {
      notifier().onNicknameChanged('ㄱㄴ', isComposing: true);
      expect(state().nicknameStatus, ProfileNicknameStatus.normal);
      notifier().onNicknameChanged('ㄱㄴ');
      expect(state().nicknameStatus, ProfileNicknameStatus.invalidCharacter);
    });

    test('사진만 바꿔도 저장 가능, 저장 성공 후 다시 비활성', () async {
      notifier().onImageSelected(
        const PickedProfileImage(path: '/a.jpg', name: 'a.jpg'),
      );
      expect(state().isSaveEnabled, isTrue);
      unawaited(notifier().onSaveClick());
      expect(repo.patches.single, (nickname: null, imagePath: '/a.jpg'));
      expect(state().isSaveEnabled, isFalse); // 저장 중 연타 방지
      repo.patchGate!.complete(
        const Ok(
          MyPageProfileModel(
            nickname: '김합합',
            profileImageUrl: 'https://x/p.webp',
          ),
        ),
      );
      await _flush();
      expect(state().selectedImage, isNull);
      expect(state().profileImageUrl, 'https://x/p.webp');
      expect(state().isSaveEnabled, isFalse);
    });

    test('저장 실패 시 버튼은 활성 유지', () async {
      notifier().onImageSelected(
        const PickedProfileImage(path: '/a.jpg', name: 'a.jpg'),
      );
      unawaited(notifier().onSaveClick());
      repo.patchGate!.complete(Err(Exception('503')));
      await _flush();
      expect(state().isSaveEnabled, isTrue);
    });

    test('저장 시 닉네임 중복(409)이면 중복 문구', () async {
      notifier().onNicknameChanged('판다');
      await Future<void>.delayed(const Duration(milliseconds: 550));
      repo.validations['판다']!.complete(
        const Ok(NicknameValidationResult.available),
      );
      await _flush();
      unawaited(notifier().onSaveClick());
      expect(repo.patches.single.nickname, '판다');
      final req = RequestOptions(path: '/');
      repo.patchGate!.complete(
        Err(
          DioException(
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 409),
          ),
        ),
      );
      await _flush();
      expect(state().nicknameStatus, ProfileNicknameStatus.duplicated);
      expect(state().isSaveEnabled, isFalse);
    });
  });

  test('프로필을 받아 오기 전에는 입력이 반영되지 않는다', () async {
    final repo = FakeMyPageRepository();
    final c = ProviderContainer(
      overrides: [myPageRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    c.listen(profileProvider, (_, _) {});
    c.read(profileProvider.notifier).onNicknameChanged('판다');
    expect(c.read(profileProvider).nickname, '');
    await _flush();
    expect(c.read(profileProvider).nickname, '김합합');
  });

  group('찜한 공고', () {
    late FakeScrapRepository repo;
    late ProviderContainer c;
    bool scrapped() => c.read(scrapListProvider).scrapList.single.isScrapped;

    setUp(() async {
      repo = FakeScrapRepository();
      c = ProviderContainer(
        overrides: [scrapRepositoryProvider.overrideWithValue(repo)],
      );
      c.listen(scrapListProvider, (_, _) {});
      await _flush();
    });
    tearDown(() => c.dispose());

    test('해제해도 목록에 남고 버튼만 바로 바뀐다', () async {
      unawaited(c.read(scrapListProvider.notifier).onScrapClick(1));
      expect(scrapped(), isFalse);
      repo.requests.single.gate.complete(const Ok(false));
      await _flush();
      expect(c.read(scrapListProvider).scrapList, hasLength(1));
      expect(scrapped(), isFalse);
    });

    test('실패하면 요청 전 상태로 되돌린다', () async {
      unawaited(c.read(scrapListProvider.notifier).onScrapClick(1));
      repo.requests.single.gate.complete(Err(Exception('x')));
      await _flush();
      expect(scrapped(), isTrue);
    });

    test('연타하면 요청은 하나씩, 마지막 선택만 서버에 반영', () async {
      final n = c.read(scrapListProvider.notifier);
      unawaited(n.onScrapClick(1)); // 해제
      unawaited(n.onScrapClick(1)); // 다시 찜
      unawaited(n.onScrapClick(1)); // 다시 해제
      expect(scrapped(), isFalse);
      expect(repo.requests, hasLength(1)); // 첫 요청이 끝날 때까지 기다림
      repo.requests[0].gate.complete(const Ok(false));
      await _flush();
      // 마지막 선택(해제)이 이미 서버와 같으므로 더 보내지 않는다.
      expect(repo.requests, hasLength(1));
      expect(scrapped(), isFalse);
    });

    test('다른 화면의 찜 요청이 끝난 뒤에 목록을 불러온다', () async {
      final pending = c.read(scrapSyncProvider).setScrapped(1, false);
      repo.scraps = const [];
      var loaded = false;
      unawaited(
        c
            .read(scrapListProvider.notifier)
            .getScraps()
            .then((_) => loaded = true),
      );
      await _flush();
      expect(loaded, isFalse);
      repo.requests.single.gate.complete(const Ok(false));
      await pending;
      await _flush();
      await _flush();
      expect(loaded, isTrue);
      expect(c.read(scrapListProvider).scrapList, isEmpty);
    });

    test('진행 중 다시 누르면 끝난 뒤 이어서 보낸다', () async {
      final n = c.read(scrapListProvider.notifier);
      unawaited(n.onScrapClick(1)); // 해제
      unawaited(n.onScrapClick(1)); // 다시 찜
      repo.requests[0].gate.complete(const Ok(false));
      await _flush();
      expect(repo.requests.map((r) => r.post), [false, true]);
      expect(scrapped(), isTrue);
      repo.requests[1].gate.complete(const Ok(true));
      await _flush();
      expect(scrapped(), isTrue);
    });
  });

  group('합격 인증 재제출', () {
    late FakePassCertificationRepository repo;
    late _UploadRepo uploadRepo;
    late ProviderContainer c;
    final provider = passCertificationDetailProvider(501);
    PassCertificationDetailState state() => c.read(provider);

    PickedProofImage picked(String name, {int size = 1000}) =>
        PickedProofImage(path: '/$name', name: name, sizeBytes: size);

    setUp(() async {
      repo = FakePassCertificationRepository();
      uploadRepo = _UploadRepo();
      c = ProviderContainer(
        overrides: [
          passCertificationRepositoryProvider.overrideWithValue(repo),
          registerRepositoryProvider.overrideWithValue(uploadRepo),
        ],
      );
      c.listen(provider, (_, _) {});
      await _flush();
      c.read(provider.notifier).onSubmitClick();
    });
    tearDown(() => c.dispose());

    test('n은 정상 이미지만, 업로드가 끝나야 제출 가능', () async {
      c.read(provider.notifier).onImagesPicked([
        picked('a.jpg'),
        picked('b.gif'),
        picked('c.png', size: maxProofImageBytes + 1),
        picked('d.jpg'),
      ]);
      expect(state().newImages, hasLength(3)); // 최대 3장
      expect(state().validImageCount, 1);
      expect(state().isResubmitEnabled, isFalse);
      uploadRepo.uploads['/a.jpg']!.complete(const Ok(7));
      await _flush();
      expect(state().isResubmitEnabled, isTrue);

      unawaited(c.read(provider.notifier).onResubmitClick());
      expect(repo.puts.single, [7]);
      repo.putGate!.complete(const Ok(null));
      await _flush();
      expect(state().isSubmitted, isTrue);
    });

    test('제출 실패 시 머무르고 다시 누를 수 있다', () async {
      c.read(provider.notifier).onImagesPicked([picked('a.jpg')]);
      uploadRepo.uploads['/a.jpg']!.complete(const Ok(7));
      await _flush();
      unawaited(c.read(provider.notifier).onResubmitClick());
      repo.putGate!.complete(Err(Exception('500')));
      await _flush();
      expect(state().isSubmitted, isFalse);
      expect(state().isResubmitEnabled, isTrue);
    });

    test('지운 사진의 늦은 업로드 결과는 새로 넣은 사진에 영향 없음', () async {
      final n = c.read(provider.notifier);
      n.onImagesPicked([picked('a.jpg')]);
      final old = uploadRepo.uploads['/a.jpg']!;
      n.onDeleteImageClick('/a.jpg');
      n.onImagesPicked([picked('a.jpg')]);
      uploadRepo.uploads['/a.jpg']!.complete(const Ok(9));
      await _flush();
      old.complete(Err(Exception('x')));
      await _flush();
      expect(state().newImages.single.imageId, 9);
      expect(state().newImages.single.isValid, isTrue);
    });

    test('이미지 id를 못 쓴다는 오류면 다시 올린다', () async {
      c.read(provider.notifier).onImagesPicked([picked('a.jpg')]);
      uploadRepo.uploads['/a.jpg']!.complete(const Ok(7));
      await _flush();
      unawaited(c.read(provider.notifier).onResubmitClick());
      final req = RequestOptions(path: '/');
      repo.putGate!.complete(
        Err(
          DioException(
            requestOptions: req,
            response: Response(
              requestOptions: req,
              statusCode: 409,
              data: {'code': 'IMAGE_ALREADY_ATTACHED'},
            ),
          ),
        ),
      );
      await _flush();
      expect(state().isResubmitEnabled, isFalse);
      uploadRepo.uploads['/a.jpg']!.complete(const Ok(8));
      await _flush();
      expect(state().newImages.single.imageId, 8);
    });
  });

  test('마이페이지 요약 실패 시 에러 화면', () async {
    final repo = FakeMyPageRepository()..summary = Err(Exception('x'));
    final c = ProviderContainer(
      overrides: [myPageRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    c.listen(myPageProvider, (_, _) {});
    await _flush();
    await _flush();
    expect(c.read(myPageProvider).isError, isTrue);
  });
}
