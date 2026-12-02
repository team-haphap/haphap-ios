import 'dart:async';

import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/myapplication/my_application_model.dart';
import 'package:haphap_ios/data/model/mypage/mypage_model.dart';
import 'package:haphap_ios/data/model/mypage/mypage_summary_model.dart';
import 'package:haphap_ios/data/model/passcertification/pass_certification_model.dart';
import 'package:haphap_ios/data/model/scrap/scrap_model.dart';
import 'package:haphap_ios/data/repository/api/mypage/mypage_repository.dart';
import 'package:haphap_ios/data/repository/api/passcertification/pass_certification_repository.dart';
import 'package:haphap_ios/data/repository/api/scrap/scrap_repository.dart';

class FakeMyPageRepository implements MyPageRepository {
  Result<MyPageSummaryModel> summary = const Ok(
    MyPageSummaryModel(
      nickname: '익명의 조르디',
      profileImageUrl: '',
      point: 300,
      rejectedCertificationCount: 0,
      approvedCertificationCount: 0,
      hasUpcomingAnnouncement: false,
      recentPassCardIds: [],
    ),
  );
  Result<List<MyRecentApplicationModel>> preview = const Ok([]);

  final applicationRequests = <MyApplicationFilter>[];
  final applicationGates = <Completer<Result<MyApplicationListModel>>>[];

  String nickname = '김합합';
  final validations = <String, Completer<Result<NicknameValidationResult>>>{};
  Completer<Result<MyPageProfileModel>>? patchGate;
  final patches = <({String? nickname, String? imagePath})>[];

  @override
  Future<Result<MyPageSummaryModel>> getMyPageSummary() async => summary;

  @override
  Future<Result<List<MyRecentApplicationModel>>>
  getMyRegistrationsPreview() async => preview;

  @override
  Future<Result<MyApplicationListModel>> getMyApplicationList(
    MyApplicationFilter filter,
  ) {
    applicationRequests.add(filter);
    final gate = Completer<Result<MyApplicationListModel>>();
    applicationGates.add(gate);
    return gate.future;
  }

  @override
  Future<Result<MyPageProfileModel>> getProfile() async =>
      Ok(MyPageProfileModel(nickname: nickname, profileImageUrl: ''));

  @override
  Future<Result<NicknameValidationResult>> getNicknameValidation(
    String nickname,
  ) => (validations[nickname] = Completer()).future;

  @override
  Future<Result<MyPageProfileModel>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  }) {
    patches.add((nickname: nickname, imagePath: imagePath));
    return (patchGate = Completer()).future;
  }

  @override
  Future<Result<MyPageModel>> getMyPage() => throw UnimplementedError();

  @override
  Future<Result<void>> deleteMember(String reason, String? etcReason) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> postLogout() => throw UnimplementedError();
}

class FakeScrapRepository implements ScrapRepository {
  List<ScrapModel> scraps = const [
    ScrapModel(
      postingId: 1,
      logoImageUrl: '',
      companyName: '카카오',
      category: '개발/데이터',
      title: '공고1',
    ),
  ];
  final requests =
      <({int postingId, bool post, Completer<Result<bool>> gate})>[];

  @override
  Future<Result<List<ScrapModel>>> getScraps() async => Ok(scraps);

  @override
  Future<Result<bool>> postScrap(int postingId) {
    final gate = Completer<Result<bool>>();
    requests.add((postingId: postingId, post: true, gate: gate));
    return gate.future;
  }

  @override
  Future<Result<bool>> deleteScrap(int postingId) {
    final gate = Completer<Result<bool>>();
    requests.add((postingId: postingId, post: false, gate: gate));
    return gate.future;
  }
}

class FakePassCertificationRepository implements PassCertificationRepository {
  Result<PassCertificationDetailModel> detail = const Ok(
    PassCertificationDetailModel(
      companyName: '가온테크',
      title: '서비스 기획 인턴',
      stageName: '서류',
      submittedDate: '2026.10.15.',
      rejectReason: '첨부 이미지에서 공고명과 합격 여부를 확인하기 어려워요.',
      imageUrls: ['https://example.com/a.png'],
    ),
  );
  Result<List<PassCertificationModel>> rejected = const Ok([]);
  final puts = <List<int>>[];
  Completer<Result<void>>? putGate;

  @override
  Future<Result<List<PassCertificationModel>>>
  getRejectedCertifications() async => rejected;

  @override
  Future<Result<PassCertificationDetailModel>> getCertificationDetail(
    int registrationId,
  ) async => detail;

  @override
  Future<Result<void>> putVerificationImages(
    int registrationId,
    List<int> imageIds,
  ) {
    puts.add(imageIds);
    return (putGate = Completer()).future;
  }
}
