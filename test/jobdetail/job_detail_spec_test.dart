import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/presentation/scrap/scrap_sync.dart';
import 'package:haphap_ios/presentation/jobdetail/job_detail_notifier.dart';
import 'package:haphap_ios/presentation/mypage/mypage_riverpod.dart';
import 'package:haphap_ios/data/repository/api/scrap/scrap_repository.dart';
import 'package:haphap_ios/data/model/scrap/scrap_model.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/mapper/detail/job_detail_mapper.dart';
import 'package:haphap_ios/data/model/detail/job_detail_model.dart';
import 'package:haphap_ios/data/model/detail/job_result_model.dart';
import 'package:haphap_ios/data/model/detail/job_result_tab_model.dart';
import 'package:haphap_ios/data/model/detail/job_step_list_model.dart';
import 'package:haphap_ios/data/model/detail/job_step_model.dart';
import 'package:haphap_ios/data/model/detail/job_title_model.dart';
import 'package:haphap_ios/data/remote/dto/detail/job_detail_dto.dart';
import 'package:haphap_ios/data/remote/dto/detail/job_detail_stage_statistic_dto.dart';
import 'package:haphap_ios/data/remote/dto/detail/job_detail_stage_status_dto.dart';
import 'package:haphap_ios/data/repository/api/detail/job_detail_repository.dart';
import 'package:haphap_ios/data/repository/api/viewcount/view_count_repository.dart';
import 'package:haphap_ios/presentation/jobdetail/job_detail_page.dart';
import 'package:haphap_ios/presentation/jobdetail/job_detail_riverpod.dart';
import 'package:haphap_ios/presentation/jobdetail/type/job_step_status.dart';
import 'package:haphap_ios/presentation/jobdetail/widgets/job_detail_title_section.dart';

const _tabs = [
  JobResultTabModel(stageId: 26, stageName: '서류'),
  JobResultTabModel(stageId: 27, stageName: '1차 면접'),
  JobResultTabModel(stageId: 28, stageName: '2차 면접'),
];

class _Repo implements JobDetailRepository {
  int detailCalls = 0;
  int stageCalls = 0;
  int? defaultStageId = 27;
  final statistics = <int, List<Completer<Result<JobResultModel>>>>{};
  final alarmCalls = <String>[];
  Completer<Result<void>>? alarm;

  Completer<void>? detailGate;
  bool alarmEnabledOnServer = false;
  bool scrappedOnServer = false;
  bool detailFails = false;

  @override
  Future<Result<JobDetailModel>> getJobPostingDetail(int postingId) async {
    detailCalls++;
    final enabled = alarmEnabledOnServer; // 요청 시점의 서버 값.
    final scrapped = scrappedOnServer;
    final gate = detailGate;
    if (gate != null) await gate.future;
    if (detailFails) return Err(Exception('404 POSTING_NOT_FOUND'));
    return Ok(
      JobDetailModel(
        titleInfo: JobTitleModel(companyName: '카카오 $detailCalls'),
        alarmEnabled: enabled,
        isScrapped: scrapped,
      ),
    );
  }

  @override
  Future<Result<List<JobResultTabModel>>> getJobPostingStages(
    int postingId,
  ) async {
    stageCalls++;
    return const Ok(_tabs);
  }

  @override
  Future<Result<JobStepListModel>> getJobPostingStageStatuses(
    int postingId,
  ) async => Ok(
    JobStepListModel(
      steps: const [
        JobStepModel(
          stageId: 26,
          number: 1,
          stageName: '서류',
          status: JobStepStatus.completed,
        ),
      ],
      defaultSelectedStageId: defaultStageId,
    ),
  );

  @override
  Future<Result<JobResultModel>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  ) {
    final c = Completer<Result<JobResultModel>>();
    statistics.putIfAbsent(stageId, () => []).add(c);
    return c.future;
  }

  @override
  Future<Result<void>> setJobPostingAlarm(int postingId) {
    alarmCalls.add('set');
    return (alarm = Completer()).future;
  }

  @override
  Future<Result<void>> deleteJobPostingAlarm(int postingId) {
    alarmCalls.add('delete');
    return (alarm = Completer()).future;
  }
}

class _Scraps implements ScrapRepository {
  final calls = <String>[];
  Completer<Result<bool>>? gate;

  @override
  Future<Result<List<ScrapModel>>> getScraps() async => const Ok([]);

  @override
  Future<Result<bool>> postScrap(int postingId) {
    calls.add('post');
    return (gate = Completer()).future;
  }

  @override
  Future<Result<bool>> deleteScrap(int postingId) {
    calls.add('delete');
    return (gate = Completer()).future;
  }
}

class _Views implements ViewCountRepository {
  @override
  Future<Result<void>> patchRecordView(int postingId) async => const Ok(null);
  @override
  Future<Result<void>> patchViewCount(int postingId) async => const Ok(null);
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Repo repo;
  late _Scraps scraps;
  late ProviderContainer c;

  setUp(() {
    repo = _Repo();
    scraps = _Scraps();
    c = ProviderContainer(
      overrides: [
        jobDetailRepositoryProvider.overrideWithValue(repo),
        scrapRepositoryProvider.overrideWithValue(scraps),
        viewCountRepositoryProvider.overrideWithValue(_Views()),
      ],
    );
  });
  void start() => c.listen(jobDetailProvider(7), (_, _) {});
  tearDown(() => c.dispose());

  test('처음엔 서버가 정한 현재 전형 칩이 선택되고 그 집계를 부른다', () async {
    start();
    await _settle();
    expect(c.read(jobDetailProvider(7)).selectedTab, 1);
    expect(repo.statistics.keys, [27]);
  });

  test('공고 푸시로 열면 알림의 전형을 먼저 조회한다', () async {
    start();
    c.read(jobDetailProvider(7).notifier).setNotificationStage(28);
    await _settle();
    expect(c.read(jobDetailProvider(7)).selectedTab, 2);
    expect(repo.statistics.keys, [28]);
  });

  test('푸시 전형이 공고의 목록에 없으면 현재 전형을 조회한다', () async {
    start();
    c.read(jobDetailProvider(7).notifier).setNotificationStage(999);
    await _settle();
    expect(c.read(jobDetailProvider(7)).selectedTab, 1);
    expect(repo.statistics.keys, [27]);
  });

  test('현재 전형이 없으면(시작 전) 첫 번째 전형', () async {
    repo.defaultStageId = null;
    start();
    await _settle();
    expect(c.read(jobDetailProvider(7)).selectedTab, 0);
    expect(repo.statistics.keys, [26]);
  });

  test('칩을 빠르게 바꾸면 늦게 온 이전 칩 숫자는 버린다', () async {
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    n.updateSelectedTab(0);
    n.updateSelectedTab(2);
    repo.statistics[28]!.last.complete(const Ok(JobResultModel(passCount: 3)));
    repo.statistics[26]!.last.complete(const Ok(JobResultModel(passCount: 9)));
    await _settle();
    final s = c.read(jobDetailProvider(7));
    expect(s.selectedTab, 2);
    expect(s.result.passCount, 3);
  });

  test('새로고침: 모든 정보를 다시 부르고, 고른 칩은 유지한다', () async {
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    n.updateSelectedTab(0);
    final refresh = n.onRefreshClick();
    n.onRefreshClick(); // 연타는 한 번만.
    await _settle();
    expect(repo.detailCalls, 2);
    expect(repo.stageCalls, 2);
    expect(c.read(jobDetailProvider(7)).selectedTab, 0);
    expect(c.read(jobDetailProvider(7)).titleInfo.companyName, '카카오 2');
    repo.statistics[26]!.last.complete(const Ok(JobResultModel()));
    await refresh;
  });

  test('알림 버튼 연타는 한 번만 요청, 성공하면 상태가 바뀐다', () async {
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    n.onAlarmClick();
    n.onAlarmClick();
    expect(repo.alarmCalls, ['set']);
    repo.alarm!.complete(const Ok(null));
    await _settle();
    expect(c.read(jobDetailProvider(7)).isAlarmActive, isTrue);
    n.onAlarmClick();
    expect(repo.alarmCalls, ['set', 'delete']);
    repo.alarm!.complete(Err(Exception('offline')));
    await _settle();
    expect(c.read(jobDetailProvider(7)).isAlarmActive, isTrue);
  });

  test('늦게 온 새로고침 응답이 방금 바꾼 알림 상태를 되돌리지 않는다', () async {
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    repo.detailGate = Completer();
    n.onRefreshClick(); // 알림 꺼짐(false) 시점의 상세 요청.
    await _settle();
    n.onAlarmClick();
    repo.alarm!.complete(const Ok(null));
    await _settle();
    expect(c.read(jobDetailProvider(7)).isAlarmActive, isTrue);
    repo.detailGate!.complete();
    await _settle();
    expect(c.read(jobDetailProvider(7)).isAlarmActive, isTrue);
  });

  test('공고 정보를 받기 전에는 알림·등록이 동작하지 않는다', () async {
    repo.detailGate = Completer();
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    n.onAlarmClick();
    n.onRegisterClick();
    expect(repo.alarmCalls, isEmpty);
    expect(c.read(jobDetailProvider(7)).sideEffect, isNull);
    repo.detailGate!.complete();
    await _settle();
    expect(c.read(jobDetailProvider(7)).hasLoadedDetail, isTrue);
  });

  test('칩을 바꾸면 새 집계가 올 때까지 이전 숫자를 쓰지 않는다(실패 포함)', () async {
    start();
    await _settle();
    final n = c.read(jobDetailProvider(7).notifier);
    repo.statistics[27]!.last.complete(const Ok(JobResultModel(passCount: 9)));
    await _settle();
    expect(c.read(jobDetailProvider(7)).resultStageId, 27);
    n.updateSelectedTab(0);
    repo.statistics[26]!.last.complete(Err(Exception('offline')));
    await _settle();
    expect(c.read(jobDetailProvider(7)).resultStageId, isNull);
  });

  group('서버 응답', () {
    Map<String, dynamic> reg(int id, String at, [String r = 'PASS']) => {
      'registrationId': id,
      'stage': '서류',
      'nickName': '익명의 캔디',
      'registrationResult': r,
      'feedCreatedAt': at,
    };

    test('실시간 제보: 오늘 것만, 최대 15개, 낯선 결과는 건너뜀', () {
      final dto = JobDetailDto.fromJson({
        'registrations': [
          reg(1, '2026-12-02T12:21:59.9', 'WEIRD'),
          for (var i = 2; i < 20; i++) reg(i, '2026-12-02T12:21:59.9'),
          reg(99, '2026-12-01T23:59:00'),
        ],
      });
      final reports = dto.toStepReportModels(now: DateTime(2026, 12, 2, 13));
      expect(reports.length, 15);
      expect(reports.first.id, 2);
      expect(reports.first.time, '12:21'); // 초는 버림.
      expect(
        dto.toStepReportModels(now: DateTime(2026, 12, 3)).length,
        0,
      ); // 날짜가 바뀌면 소멸.
    });

    test('빈 값이 있어도 상세 화면이 깨지지 않는다', () {
      final dto = JobDetailDto.fromJson({
        'companyName': '카카오',
        'postingTitle': null,
        'location': null,
        'summary': {
          'registeredCount': 2,
          'profileImages': [
            {'userId': 1, 'profileImageUrl': null},
            'broken',
          ],
        },
        'registrations': null,
      });
      final model = dto.toModel();
      expect(model.titleInfo.companyName, '카카오');
      expect(model.titleInfo.keywords, isEmpty); // 있는 정보만.
      expect(model.participant.profileImages, ['']);
      expect(model.reports, isEmpty);
      expect(model.alarmEnabled, isFalse);
    });

    test('전형 상태: 처음 선택 전형 없음(null)·모르는 상태 허용, 순서대로', () {
      final dto = JobDetailStageStatusListDto.fromJson({
        'stages': [
          {'stageId': 2, 'orderIndex': 2, 'stageName': '면접', 'status': 'X'},
          {
            'stageId': 1,
            'orderIndex': 1,
            'stageName': '서류',
            'status': 'IN_PROGRESS',
          },
        ],
        'defaultSelectedStageId': null,
      });
      final model = dto.toJobStepListModel();
      expect(model.defaultSelectedStageId, isNull);
      expect(model.steps.map((e) => e.stageId), [1, 2]);
      expect(model.steps.map((e) => e.number), [1, 2]);
      expect(model.steps.last.status, JobStepStatus.upcoming);
      expect(
        JobDetailStageStatisticDto.fromJson({'stageId': 1}).toModel().passCount,
        0,
      );
    });
  });

  testWidgets('기업 정보가 길어도 넘치지 않고 다음 줄로', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: JobDetailTitleSection(
              companyName: '카카오',
              jobTitle: '아주 긴 공고명 아주 긴 공고명 아주 긴 공고명 아주 긴 공고명',
              keywords: ['개발/데이터', '판교 오피스 아지트 본관', '신입·경력 무관'],
              statusText: '레퍼런스체크(최종) 진행 중',
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('레퍼런스체크(최종) 진행 중'), findsOneWidget);
  });

  testWidgets('공고를 처음부터 못 불러오면 에러 처리 뷰(등록하기 없음)', (tester) async {
    final r = _Repo()..detailFails = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          jobDetailRepositoryProvider.overrideWithValue(r),
          viewCountRepositoryProvider.overrideWithValue(_Views()),
        ],
        child: const MaterialApp(home: JobDetailPage(postingId: 7)),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('문제가 발생했어요!'), findsOneWidget);
    expect(find.text('일시적인 오류가 발생했어요\n잠시 후 다시 시도해주세요'), findsOneWidget);
    expect(find.text('등록하기'), findsNothing);
  });

  group('찜', () {
    JobDetailState state() => c.read(jobDetailProvider(7));

    test('서버의 찜 상태로 시작하고, 받기 전에는 눌러도 요청 안 함', () async {
      repo.scrappedOnServer = true;
      repo.detailGate = Completer();
      start();
      await _settle();
      await c.read(jobDetailProvider(7).notifier).onScrapClick();
      expect(scraps.calls, isEmpty);
      repo.detailGate!.complete();
      await _settle();
      expect(state().isScrapActive, isTrue);
    });

    test('연타해도 한 번만, 성공하면 서버 응답대로 바뀐다', () async {
      start();
      await _settle();
      final n = c.read(jobDetailProvider(7).notifier);
      unawaited(n.onScrapClick());
      unawaited(n.onScrapClick());
      expect(scraps.calls, ['post']);
      scraps.gate!.complete(const Ok(true));
      await _settle();
      expect(state().isScrapActive, isTrue);
      unawaited(n.onScrapClick());
      expect(scraps.calls, ['post', 'delete']);
      scraps.gate!.complete(const Ok(false));
      await _settle();
      expect(state().isScrapActive, isFalse);
    });

    test('실패하면 그대로', () async {
      start();
      await _settle();
      unawaited(c.read(jobDetailProvider(7).notifier).onScrapClick());
      scraps.gate!.complete(Err(Exception('500')));
      await _settle();
      expect(state().isScrapActive, isFalse);
    });

    test('찜한 뒤 늦게 온 이전 상세 응답이 되돌리지 않는다', () async {
      start();
      await _settle();
      final n = c.read(jobDetailProvider(7).notifier);
      repo.detailGate = Completer();
      unawaited(n.onRefreshClick());
      await _settle();
      unawaited(n.onScrapClick());
      scraps.gate!.complete(const Ok(true));
      await _settle();
      repo.detailGate!.complete(); // 찜 전 값(false)을 가진 응답
      await _settle();
      expect(state().isScrapActive, isTrue);
    });

    test('요청 중 받은 상세 값은 내 찜 요청이 실패하면 적용', () async {
      start();
      await _settle();
      final n = c.read(jobDetailProvider(7).notifier);
      unawaited(n.onScrapClick()); // 추가 요청(대기)
      repo.scrappedOnServer = true; // 다른 기기에서 이미 찜
      await n.onRefreshClick();
      expect(state().isScrapActive, isFalse);
      scraps.gate!.complete(Err(Exception('500')));
      await _settle();
      expect(state().isScrapActive, isTrue);
    });

    test('찜 목록에서 보낸 취소가 끝나면 상세도 그 결과로 맞춘다', () async {
      // 목록 쪽 요청(같은 앱 공용 경로)이 진행 중일 때 상세를 연다.
      repo.scrappedOnServer = true;
      final pending = c.read(scrapSyncProvider).setScrapped(7, false);
      start();
      await _settle();
      expect(state().isScrapActive, isFalse); // 조회 값(true)을 바로 쓰지 않음
      scraps.gate!.complete(const Ok(false));
      await pending;
      await _settle();
      expect(state().isScrapActive, isFalse);
      // 이후 하트를 누르면 추가(POST)가 나간다.
      unawaited(c.read(jobDetailProvider(7).notifier).onScrapClick());
      expect(scraps.calls.last, 'post');
    });
  });
}
