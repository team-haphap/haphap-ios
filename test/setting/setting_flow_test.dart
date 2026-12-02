import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/account/account_model.dart';
import 'package:haphap_ios/data/model/mypage/mypage_model.dart';
import 'package:haphap_ios/data/repository/api/account/account_repository.dart';
import 'package:haphap_ios/data/repository/api/mypage/mypage_repository.dart';
import 'package:haphap_ios/presentation/leave/leave_notifier.dart';
import 'package:haphap_ios/presentation/leave/leave_page.dart';
import 'package:haphap_ios/presentation/leave/type/leave_reason_type.dart';
import 'package:haphap_ios/presentation/mypage/mypage_riverpod.dart';
import 'package:haphap_ios/presentation/setting/account/account_page.dart';
import 'package:haphap_ios/presentation/setting/account/account_riverpod.dart';
import 'package:haphap_ios/presentation/setting/setting_notifier.dart';
import 'package:haphap_ios/presentation/setting/setting_page.dart';
import 'package:haphap_ios/presentation/setting/setting_riverpod.dart';

class FakeAccountRepository implements AccountRepository {
  int calls = 0;
  Result<AccountModel> result = const Ok(
    AccountModel(
      name: '박연수',
      email: 'haphapsoptofficialyeonsoo@naver.com',
      provider: AccountProvider.kakao,
    ),
  );
  @override
  Future<Result<AccountModel>> getAccount() async {
    calls++;
    return result;
  }
}

class FakeMemberRepository implements MyPageRepository {
  // 이 테스트에서 쓰지 않는 마이페이지 조회 기능.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  int logoutCalls = 0;
  int leaveCalls = 0;
  final logout = Completer<Result<void>>();
  final leave = Completer<Result<void>>();
  @override
  Future<Result<void>> postLogout() {
    logoutCalls++;
    return logout.future;
  }

  @override
  Future<Result<void>> deleteMember(String reason, String? etcReason) {
    leaveCalls++;
    return leave.future;
  }

  @override
  Future<Result<MyPageModel>> getMyPage() => throw UnimplementedError();
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Pretendard')
      ..addFont(rootBundle.load('assets/fonts/Pretendard-Regular.ttf'));
    await loader.load();
  });

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget page, {
    FakeAccountRepository? account,
    FakeMemberRepository? member,
    Future<bool> Function()? mail,
    double textScale = 1,
  }) async {
    final container = ProviderContainer(
      overrides: [
        accountRepositoryProvider.overrideWithValue(
          account ?? FakeAccountRepository(),
        ),
        myPageRepositoryProvider.overrideWithValue(
          member ?? FakeMemberRepository(),
        ),
        supportMailLauncherProvider.overrideWithValue(mail ?? () async => true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: UniqueKey(),
        container: container,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('설정 계정 정보 진입, 실제 이름과 읽기 전용 필드 표시', (tester) async {
    await pump(tester, const SettingPage());
    await tester.tap(find.text('계정 정보'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountPage), findsOneWidget);
    expect(find.text('박연수'), findsOneWidget);
    expect(find.text('카카오'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('계정 API 실패 후 재시도로 애플 계정 표시', (tester) async {
    final account = FakeAccountRepository()..result = Err(Exception('offline'));
    await pump(tester, const AccountPage(), account: account);
    expect(find.text('문제가 발생했어요!'), findsOneWidget);
    account.result = const Ok(
      AccountModel(name: '', email: '', provider: AccountProvider.apple),
    );
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(account.calls, 2);
    expect(find.text('애플'), findsOneWidget);
    expect(find.text('-'), findsNWidgets(2));
  });

  testWidgets('긴 이름과 이메일, 작은 화면·큰 글씨에도 overflow 없음', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final account = FakeAccountRepository()
      ..result = Ok(
        AccountModel(
          name: '박연수' * 100,
          email: 'long' * 100,
          provider: AccountProvider.unknown,
        ),
      );
    await pump(tester, const AccountPage(), account: account, textScale: 1.5);
    expect(find.text('알 수 없음'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .where((t) => (t.data?.length ?? 0) > 100);
    expect(
      texts.every(
        (t) => t.maxLines == 1 && t.overflow == TextOverflow.ellipsis,
      ),
      isTrue,
    );
  });

  testWidgets('문의하기는 메일 작성기 호출', (tester) async {
    var calls = 0;
    await pump(
      tester,
      const SettingPage(),
      mail: () async {
        calls++;
        return true;
      },
    );
    await tester.tap(find.text('문의하기'));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('메일 앱 없음·예외는 화면 이탈 없이 처리', (tester) async {
    await pump(
      tester,
      const SettingPage(),
      mail: () async => throw StateError('no handler'),
    );
    await tester.tap(find.text('문의하기'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(SettingPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('로그아웃 모달 바깥 터치 무시, 취소는 서버 호출 없음', (tester) async {
    final member = FakeMemberRepository();
    await pump(tester, const SettingPage(), member: member);
    await tester.tap(find.text('로그아웃'));
    await tester.pumpAndSettle();
    expect(find.text('로그아웃 하시겠습니까?'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('로그아웃 하시겠습니까?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.text('로그아웃 하시겠습니까?'), findsNothing);
    expect(member.logoutCalls, 0);
  });

  testWidgets('로그아웃 요청 중 다른 화면 진입 금지, 실패 후 재시도 가능', (tester) async {
    final member = FakeMemberRepository();
    final container = await pump(tester, const SettingPage(), member: member);
    await tester.tap(find.text('로그아웃'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원 탈퇴'), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(LeavePage), findsNothing);
    expect(member.logoutCalls, 1);
    member.logout.complete(Err(Exception('offline')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(container.read(settingProvider).settingUiState, SettingUiState.idle);
    expect(container.read(settingProvider).isLoggedOut, isFalse);
  });

  test('탈퇴 공백 사유 금지·중복 요청 방지·실패 후 재시도 활성화', () async {
    final member = FakeMemberRepository();
    final c = ProviderContainer(
      overrides: [myPageRepositoryProvider.overrideWithValue(member)],
    );
    addTearDown(c.dispose);
    c.listen(leaveProvider, (_, _) {});
    final n = c.read(leaveProvider.notifier);
    n.onReasonClick(LeaveReasonType.etc);
    n.onEtcReasonChanged('   ');
    await n.onLeaveClick('   ');
    expect(member.leaveCalls, 0);
    n.onReasonClick(LeaveReasonType.values.first);
    final request = n.onLeaveClick('');
    await n.onLeaveClick('');
    expect(member.leaveCalls, 1);
    member.leave.complete(Err(Exception('offline')));
    await request;
    expect(c.read(leaveProvider).isButtonEnabled, isTrue);
    expect(c.read(leaveProvider).isLeaveCompleted, isFalse);
  });

  test('탈퇴·로그아웃 notifier 폐기 뒤 도착한 응답은 무시', () async {
    final member = FakeMemberRepository();
    final c = ProviderContainer(
      overrides: [myPageRepositoryProvider.overrideWithValue(member)],
    );
    c.listen(leaveProvider, (_, _) {});
    c.listen(settingProvider, (_, _) {});
    c.read(leaveProvider.notifier).onReasonClick(LeaveReasonType.values.first);
    final leave = c.read(leaveProvider.notifier).onLeaveClick('');
    final logout = c.read(settingProvider.notifier).onLogoutConfirm();
    c.dispose();
    member.leave.complete(const Ok(null));
    member.logout.complete(const Ok(null));
    await Future.wait([leave, logout]);
  });

  testWidgets('탈퇴 요청 중 포커스된 기타 입력은 읽기 전용, 실패 뒤 복원', (tester) async {
    final member = FakeMemberRepository();
    final c = await pump(tester, const LeavePage(), member: member);
    final n = c.read(leaveProvider.notifier);
    n.onReasonClick(LeaveReasonType.etc);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '사유');
    final request = n.onLeaveClick('사유');
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    member.leave.complete(Err(Exception('offline')));
    await request;
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isFalse);
    await tester.pump(const Duration(seconds: 4));
  });
}
