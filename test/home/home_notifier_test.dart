import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/util/result.dart';
import 'package:haphap_ios/data/model/home/home_banner_model.dart';
import 'package:haphap_ios/data/model/home/my_application_card_model.dart';
import 'package:haphap_ios/data/model/home/popular_job_card_model.dart';
import 'package:haphap_ios/data/model/home/recent_job_card_model.dart';
import 'package:haphap_ios/data/repository/api/home/home_repository.dart';
import 'package:haphap_ios/domain/entity/home/job_category.dart';
import 'package:haphap_ios/presentation/home/home_notifier.dart';
import 'package:haphap_ios/presentation/home/home_riverpod.dart';

class FakeHomeRepository implements HomeRepository {
  final popular = <Completer<Result<List<PopularJobCardModel>>>>[];
  final applications = <Completer<Result<List<MyApplicationCardModel>>>>[];

  @override
  Future<Result<List<HomeBannerModel>>> getBannerList() async => const Ok([]);

  @override
  Future<Result<List<RecentJobCardModel>>> getRecentViews() async =>
      const Ok([]);

  @override
  Future<Result<List<PopularJobCardModel>>> getPopularPostings(
    List<String>? category,
  ) {
    final request = Completer<Result<List<PopularJobCardModel>>>();
    popular.add(request);
    return request.future;
  }

  @override
  Future<Result<List<MyApplicationCardModel>>> getMyApplications() {
    final request = Completer<Result<List<MyApplicationCardModel>>>();
    applications.add(request);
    return request.future;
  }
}

const card = MyApplicationCardModel(
  id: 1,
  logoImageUrl: '',
  companyName: '회사',
  title: '지원 공고',
  category: '기획',
  currentStageStatus: null,
  dDayLabel: '',
);

Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeHomeRepository repository;
  late ProviderContainer container;
  late HomeNotifier notifier;

  setUp(() async {
    repository = FakeHomeRepository();
    container = ProviderContainer(
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(homeProvider, (_, _) {});
    notifier = container.read(homeProvider.notifier);
    await flush();
  });

  tearDown(() => container.dispose());

  test(
    'slow previous filter failure cannot overwrite latest empty success',
    () async {
      notifier.updateSelectedChips('기획');
      repository.popular[1].complete(const Ok([]));
      await flush();
      repository.popular[0].complete(Err(Exception('old request offline')));
      await flush();
      final state = container.read(homeProvider);
      expect(state.popularError, isFalse);
      expect(state.popularLoading, isFalse);
      expect(state.popularJobCardList, isEmpty);
    },
  );

  test('network failure can be retried successfully', () async {
    repository.popular[0].complete(Err(Exception('offline')));
    await flush();
    expect(container.read(homeProvider).popularError, isTrue);
    final retry = notifier.retryPopularPostings();
    expect(container.read(homeProvider).popularLoading, isTrue);
    expect(container.read(homeProvider).popularError, isFalse);
    repository.popular[1].complete(const Ok([]));
    await retry;
    expect(container.read(homeProvider).popularLoading, isFalse);
    expect(container.read(homeProvider).popularError, isFalse);
  });

  test(
    'refresh retains cached applications, deduplicates and accepts empty response',
    () async {
      final initial = notifier.refreshUserSections();
      repository.applications[0].complete(const Ok([card]));
      await initial;
      final refresh = notifier.refreshUserSections();
      await notifier.refreshUserSections();
      expect(repository.applications, hasLength(2));
      expect(container.read(homeProvider).myApplicationCardList, [card]);
      repository.applications[1].complete(const Ok([]));
      await refresh;
      expect(container.read(homeProvider).myApplicationCardList, isEmpty);
    },
  );

  test('failed refresh retains last successful user data', () async {
    final initial = notifier.refreshUserSections();
    repository.applications[0].complete(const Ok([card]));
    await initial;
    final refresh = notifier.refreshUserSections();
    repository.applications[1].complete(Err(Exception('offline')));
    await refresh;
    expect(container.read(homeProvider).myApplicationCardList, [card]);
  });

  test('pending responses after provider disposal are ignored', () async {
    final refresh = notifier.refreshUserSections();
    container.invalidate(homeProvider);
    repository.popular[0].complete(const Ok([]));
    repository.applications[0].complete(const Ok([card]));
    await refresh;
    await flush();
    expect(container.read(homeProvider).myApplicationCardList, isEmpty);
  });
  test(
    'cache survives without listeners and category is kept on reentry',
    () async {
      final initial = notifier.refreshUserSections();
      repository.applications[0].complete(const Ok([card]));
      await initial;
      notifier.updateSelectedChips('기획');
      // No NavigationPage listener is needed to retain the session cache.
      final unobserved = ProviderContainer(
        overrides: [homeRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(unobserved.dispose);
      final cached = unobserved.read(homeProvider.notifier);
      await flush();
      await flush();
      expect(identical(unobserved.read(homeProvider.notifier), cached), isTrue);
      final requests = repository.popular.length;
      notifier.onHomeEntry();
      expect(container.read(homeProvider).selectedCategories, {
        JobCategory.planning,
      });
      expect(container.read(homeProvider).myApplicationCardList, [card]);
      expect(repository.popular, hasLength(requests));
    },
  );

  test('re-entry refetches popular postings left in error state', () async {
    repository.popular[0].complete(Err(Exception('offline')));
    await flush();
    expect(container.read(homeProvider).popularError, isTrue);

    notifier.onHomeEntry();
    expect(repository.popular, hasLength(2));
    repository.popular[1].complete(const Ok([]));
    await flush();

    expect(container.read(homeProvider).popularError, isFalse);
  });

  test('re-entry does not refetch healthy popular postings', () async {
    repository.popular[0].complete(const Ok([]));
    await flush();

    notifier.onHomeEntry();

    expect(repository.popular, hasLength(1));
  });

  test('같은 직군을 다시 적용해도 오류 상태면 다시 불러온다', () async {
    notifier.applySelectedCategories({JobCategory.planning});
    repository.popular[1].complete(Err(Exception('offline')));
    await flush();
    expect(container.read(homeProvider).popularError, isTrue);
    notifier.applySelectedCategories({JobCategory.planning});
    expect(repository.popular.length, 3);
    repository.popular[2].complete(const Ok([]));
    await flush();
    expect(container.read(homeProvider).popularError, isFalse);
  });

  test('홈 재진입 갱신은 보이던 인기 목록을 지우지 않고 바꾼다', () async {
    repository.popular[0].complete(const Ok([popularCard]));
    await flush();
    notifier.refreshPopularPostings();
    expect(container.read(homeProvider).popularLoading, isFalse);
    expect(container.read(homeProvider).popularJobCardList, [popularCard]);
    repository.popular[1].complete(Err(Exception('offline')));
    await flush();
    expect(container.read(homeProvider).popularError, isFalse);
    expect(container.read(homeProvider).popularJobCardList, [popularCard]);
  });

  test('첫 로딩 중에는 재진입 갱신이 요청을 겹쳐 보내지 않는다', () async {
    notifier.refreshPopularPostings();
    expect(repository.popular.length, 1);
  });
}

const popularCard = PopularJobCardModel(
  id: 9,
  logoImageUrl: '',
  companyName: '카카오',
  title: '공고',
  category: '기획',
  nextStage: '서류',
  dDayLabel: 'D-2',
);
