import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/local/datasource/api/local_token_data_source.dart';
import 'package:haphap_ios/data/model/account/account_model.dart';
import 'package:haphap_ios/data/remote/datasource/api/mypage/mypage_data_source.dart';
import 'package:haphap_ios/data/remote/dto/base_response.dart';
import 'package:haphap_ios/data/remote/dto/mypage/leave_request_dto.dart';
import 'package:haphap_ios/data/remote/dto/mypage/logout_request_dto.dart';
import 'package:haphap_ios/data/remote/dto/mypage/mypage_response_dto.dart';
import 'package:haphap_ios/data/remote/service/mypage_service.dart';
import 'package:haphap_ios/data/repository/impl/account/account_repository_impl.dart';
import 'package:haphap_ios/data/repository/impl/mypage/mypage_repository_impl.dart';

class Tokens implements LocalTokenDataSource {
  bool cleared = false;
  @override
  Future<String?> getAccessToken() async => 'test-token';
  @override
  Future<void> clearTokens() async {
    cleared = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MemberSource implements MyPageDataSource {
  // 이 테스트에서 쓰지 않는 마이페이지 조회 기능.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  Object? failure;
  int logoutCalls = 0;
  LogoutRequestDto? logout;
  @override
  Future<void> postLogout(LogoutRequestDto requestDto) async {
    logoutCalls++;
    logout = requestDto;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> deleteMember(LeaveRequestDto requestDto) async {
    if (failure != null) throw failure!;
  }

  @override
  Future<BaseResponse<MyPageResponseDto>> getMyPage() =>
      throw UnimplementedError();
}

class StatusAdapter implements HttpClientAdapter {
  StatusAdapter(this.status);
  final int status;
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      '{}',
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  for (final status in [204, 401, 404, 500]) {
    test('HTTP adapter 탈퇴 $status 상태와 interceptor 경로', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      addTearDown(dio.close);
      final adapter = StatusAdapter(status);
      dio.httpClientAdapter = adapter;
      var failures = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onError: (e, h) {
            failures++;
            h.next(e);
          },
        ),
      );
      final future = MyPageService(
        dio,
      ).deleteMember(const LeaveRequestDto(reason: 'ETC', etcReason: '사유'));
      if (status == 500 || status == 401) {
        await expectLater(future, throwsA(isA<DioException>()));
        expect(failures, 1);
      } else {
        await future;
        expect(failures, 0);
      }
      expect(adapter.request!.method, 'DELETE');
      expect(adapter.request!.path, '/api/v1/members/me');
      expect(adapter.request!.data, {'reason': 'ETC', 'etcReason': '사유'});
    });
  }

  test('logout 401은 재발급 없이 완료, deviceId가 없으면 빈 본문', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(dio.close);
    final adapter = StatusAdapter(401);
    dio.httpClientAdapter = adapter;
    var failures = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, h) {
          failures++;
          h.next(e);
        },
      ),
    );
    await MyPageService(dio).logout(const LogoutRequestDto());
    expect(failures, 0);
    expect(adapter.request!.data, isEmpty);
    expect(adapter.request!.path, '/api/v1/auth/logout');
  });

  test('전용 account endpoint·실명·APPLE 파싱, 닉네임으로 대체하지 않음', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          expect(r.path, '/api/v1/members/me/account');
          expect(r.method, 'GET');
          h.resolve(
            Response(
              requestOptions: r,
              data: {
                'status': 200,
                'code': 'MEMBER_ACCOUNT_INFO_FETCHED',
                'message': '',
                'data': {
                  'name': '실명',
                  'anonymousName': '닉네임',
                  'email': 'relay@privaterelay.appleid.com',
                  'provider': 'APPLE',
                },
              },
            ),
          );
        },
      ),
    );
    final result = await AccountRepositoryImpl(MyPageService(dio)).getAccount();
    expect(result, isA<Ok<AccountModel>>());
    final value = (result as Ok<AccountModel>).value;
    expect(value.name, '실명');
    expect(value.provider, AccountProvider.apple);
    expect(value.email, 'relay@privaterelay.appleid.com');
  });

  test('account 비정상 응답은 빈 사용자 화면이 아니라 실패로 전달', () async {
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          h.resolve(
            Response(
              requestOptions: r,
              data: {'status': 200, 'code': 'OK', 'message': '', 'data': null},
            ),
          );
        },
      ),
    );
    expect(
      await AccountRepositoryImpl(MyPageService(dio)).getAccount(),
      isA<Err<AccountModel>>(),
    );
  });

  test('deviceId 없는 로그아웃도 서버를 호출한 뒤에만 토큰 제거', () async {
    final source = MemberSource();
    final tokens = Tokens();
    final result = await MyPageRepositoryImpl(
      source,
      tokens,
      () async => null,
    ).postLogout();
    expect(result, isA<Ok<void>>());
    expect(source.logoutCalls, 1);
    expect(source.logout!.toJson(), isEmpty);
    expect(tokens.cleared, isTrue);
  });

  for (final status in [404]) {
    test('탈퇴 재요청 $status는 완료 처리', () async {
      final source = MemberSource()
        ..failure = DioException(
          requestOptions: RequestOptions(),
          response: Response(
            requestOptions: RequestOptions(),
            statusCode: status,
          ),
        );
      final tokens = Tokens();
      expect(
        await MyPageRepositoryImpl(
          source,
          tokens,
          () async => null,
        ).deleteMember('LOW_USAGE', null),
        isA<Ok<void>>(),
      );
      expect(tokens.cleared, isTrue);
    });
  }

  test('구분 불가 탈퇴401은 거짓 완료나 로컬 토큰 삭제로 처리하지 않는다', () async {
    final source = MemberSource()
      ..failure = DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 401),
      );
    final tokens = Tokens();
    expect(
      await MyPageRepositoryImpl(
        source,
        tokens,
        () async => null,
      ).deleteMember('LOW_USAGE', null),
      isA<Err<void>>(),
    );
    expect(tokens.cleared, isFalse);
  });

  for (final status in [null, 500]) {
    test('네트워크/$status 실패는 logout·withdraw 모두 토큰 유지', () async {
      final source = MemberSource()
        ..failure = DioException(
          requestOptions: RequestOptions(),
          type: status == null
              ? DioExceptionType.connectionError
              : DioExceptionType.badResponse,
          response: status == null
              ? null
              : Response(requestOptions: RequestOptions(), statusCode: status),
        );
      final tokens = Tokens();
      final repo = MyPageRepositoryImpl(
        source,
        tokens,
        () async => 'installation',
      );
      expect(await repo.postLogout(), isA<Err<void>>());
      expect(await repo.deleteMember('LOW_USAGE', null), isA<Err<void>>());
      expect(tokens.cleared, isFalse);
    });
  }
}
