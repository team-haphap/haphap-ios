import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/data/remote/service/job_list_service.dart';
import 'package:haphap_ios/data/remote/service/search_service.dart';

void main() {
  test('공고 API의 쿼리 인코딩과 응답 파싱', () async {
    final requests = <Uri>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    addTearDown(dio.close);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options.uri);
          final isSearch = options.path == '/api/v1/search/postings';
          final data = <String, dynamic>{
            'postings': [
              <String, dynamic>{
                if (isSearch) 'postingId': 30 else 'id': 30,
                'companyName': '카카오',
                'title': '디자이너 신입 채용',
                if (isSearch)
                  'categoryName': '개발/데이터'
                else
                  'category': '개발/데이터',
                'nextStage': '1차 면접',
                if (isSearch)
                  'dDay': '발표 확인 중'
                else
                  'daysUntilNextStage': '발표 확인 중',
                'imageUrl': null,
              },
            ],
            if (isSearch) ...{'page': 0, 'size': 20, 'hasNext': false},
          };

          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {'status': 200, 'code': 'OK', 'message': '', 'data': data},
            ),
          );
        },
      ),
    );

    const categories = ['인사', '개발/데이터'];
    const keyword = ' 카카오 +&/% ';
    final listService = JobListService(dio);
    final all = (await listService.getJobList(null)).checkData();
    await listService.getJobList(categories);
    final search = (await SearchService(dio).getSearchResultList(
      q: keyword,
      category: categories,
      page: 0,
      size: 20,
    )).checkData();

    expect(requests.first.path, '/api/v1/postings/all');
    expect(requests.first.queryParametersAll, isEmpty);
    expect(requests[1].queryParametersAll['category'], categories);
    expect(requests[2].path, '/api/v1/search/postings');
    expect(requests[2].queryParametersAll, {
      'q': [keyword],
      'category': categories,
      'page': ['0'],
      'size': ['20'],
    });
    expect(all.postings.single.id, 30);
    expect(search.postings.single.postingId, 30);
    expect((search.page, search.size, search.hasNext), (0, 20, false));
  });
}
