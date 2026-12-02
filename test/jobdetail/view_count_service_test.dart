import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/remote/service/view_count_service.dart';
import 'package:haphap_ios/data/repository/impl/viewcount/view_count_repository_impl.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status);
  final int status;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add('${options.method} ${options.path}');
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('조회 기록 204(본문 없음)는 성공, 404는 실패', () async {
    final ok = _Adapter(204);
    final repo = ViewCountRepositoryImpl(
      ViewCountService(Dio()..httpClientAdapter = ok),
    );
    expect(await repo.patchRecordView(7), isA<Ok<void>>());
    expect(await repo.patchViewCount(7), isA<Ok<void>>());
    expect(ok.paths, [
      'PATCH /api/v1/postings/7/views',
      'PATCH /api/v1/postings/7/card-clicks',
    ]);

    final fail = ViewCountRepositoryImpl(
      ViewCountService(Dio()..httpClientAdapter = _Adapter(404)),
    );
    expect(await fail.patchRecordView(7), isA<Err<void>>());
  });
}
