import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../data/model/home/home_banner_model.dart';
import '../../data/model/home/my_application_card_model.dart';
import '../../data/model/home/popular_job_card_model.dart';
import '../../data/model/home/recent_job_card_model.dart';
import '../../domain/entity/home/job_category.dart';
import 'home_riverpod.dart';

/// Android `HomeContract.State`에 대응.
class HomeState {
  const HomeState({
    this.popularLoading = true,
    this.initialBannerLoading = true,
    this.initialPopularLoading = true,
    this.initialUserSectionsLoading = true,
    this.popularError = false,
    this.bannerList = const [],
    this.selectedCategories = const {},
    this.myApplicationCardList = const [],
    this.recentJobCardList = const [],
    this.popularJobCardList = const [],
  });

  final bool popularLoading;
  final bool initialBannerLoading;
  final bool initialPopularLoading;
  final bool initialUserSectionsLoading;
  final bool popularError;
  final List<HomeBannerModel> bannerList;

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final List<MyApplicationCardModel> myApplicationCardList;
  final List<RecentJobCardModel> recentJobCardList;
  final List<PopularJobCardModel> popularJobCardList;

  /// Android `CategoryChipState.queryCategoryList`에 대응 — "전체"면 null.
  List<String>? get queryCategoryList => selectedCategories.isEmpty
      ? null
      : selectedCategories.map((c) => c.label).toList();

  HomeState copyWith({
    bool? popularLoading,
    bool? initialBannerLoading,
    bool? initialPopularLoading,
    bool? initialUserSectionsLoading,
    bool? popularError,
    List<HomeBannerModel>? bannerList,
    Set<JobCategory>? selectedCategories,
    List<MyApplicationCardModel>? myApplicationCardList,
    List<RecentJobCardModel>? recentJobCardList,
    List<PopularJobCardModel>? popularJobCardList,
  }) {
    return HomeState(
      popularLoading: popularLoading ?? this.popularLoading,
      initialBannerLoading: initialBannerLoading ?? this.initialBannerLoading,
      initialPopularLoading:
          initialPopularLoading ?? this.initialPopularLoading,
      initialUserSectionsLoading:
          initialUserSectionsLoading ?? this.initialUserSectionsLoading,
      popularError: popularError ?? this.popularError,
      bannerList: bannerList ?? this.bannerList,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      myApplicationCardList:
          myApplicationCardList ?? this.myApplicationCardList,
      recentJobCardList: recentJobCardList ?? this.recentJobCardList,
      popularJobCardList: popularJobCardList ?? this.popularJobCardList,
    );
  }
}

/// Android `HomeViewModel.kt`에 대응.
class HomeNotifier extends Notifier<HomeState> {
  bool _disposed = false;
  Future<void>? _userSectionRefresh;
  int _bannerRequest = 0;

  @override
  HomeState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(_fetchAll);
    return const HomeState();
  }

  void _fetchAll() {
    if (_disposed) return;
    _fetchBannerList();
    _fetchPopularPostings();
  }

  Future<void> _fetchBannerList() async {
    final request = ++_bannerRequest;
    final result = await ref.read(homeRepositoryProvider).getBannerList();
    if (_disposed || request != _bannerRequest) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(bannerList: value, initialBannerLoading: false);
      case Err(:final error):
        state = state.copyWith(initialBannerLoading: false);
        debugPrint('배너 목록 조회 실패: $error');
    }
  }

  Future<void> _fetchMyApplications() async {
    final result = await ref.read(homeRepositoryProvider).getMyApplications();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(myApplicationCardList: value);
      case Err(:final error):
        debugPrint('내 지원 조회 실패: $error');
    }
  }

  Future<void> _fetchRecentViews() async {
    final result = await ref.read(homeRepositoryProvider).getRecentViews();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(recentJobCardList: value);
      case Err(:final error):
        debugPrint('최근 조회한 공고 조회 실패: $error');
    }
  }

  int _popularRequest = 0;

  Future<void> retryPopularPostings() => _fetchPopularPostings();

  /// 화면설계서 1-7 — 홈에 다시 들어오면 인기 공고도 최신으로. 이미 보이는
  /// 목록은 그대로 두고 뒤에서 갱신한다(실패하면 기존 목록 유지).
  Future<void> refreshPopularPostings() async {
    // 이미 불러오는 중이면(첫 진입, 칩 변경 직후) 그 결과를 쓴다.
    if (_disposed || state.popularLoading) return;
    if (state.popularError || state.popularJobCardList.isEmpty) {
      return _fetchPopularPostings();
    }
    final request = ++_popularRequest;
    final categoryParam = state.queryCategoryList;
    final result = await ref
        .read(homeRepositoryProvider)
        .getPopularPostings(categoryParam);
    if (_disposed || request != _popularRequest) return;
    if (result case Ok(
      :final value,
    ) when listEquals(state.queryCategoryList, categoryParam)) {
      state = state.copyWith(popularJobCardList: value);
    }
  }

  Future<void> _fetchPopularPostings() async {
    final request = ++_popularRequest;
    state = state.copyWith(popularLoading: true, popularError: false);
    final categoryParam = state.queryCategoryList;
    final result = await ref
        .read(homeRepositoryProvider)
        .getPopularPostings(categoryParam);
    if (_disposed || request != _popularRequest) return;
    switch (result) {
      case Ok(:final value):
        // 응답 도중 칩이 바뀌었으면 이전 요청 결과는 버린다.
        if (listEquals(state.queryCategoryList, categoryParam)) {
          state = state.copyWith(
            popularJobCardList: value,
            popularLoading: false,
            initialPopularLoading: false,
            popularError: false,
          );
        }
      case Err(:final error):
        // Android `HomeErrorComponent` — 네트워크가 안 될 때 빈 목록 대신
        // "네트워크 연결을 확인해주세요" 상태를 보여준다.
        state = state.copyWith(
          popularLoading: false,
          popularError: true,
          initialPopularLoading: false,
        );
        debugPrint('인기 공고 조회 실패: $error');
    }
  }

  /// 탭 재진입 — 화면설계서 5-8대로 고른 직군 필터는 유지한다(다른 화면에
  /// 갔다 와도 같음). 홈은 세션 동안 캐시되므로 인기 공고가 실패 상태로 남아
  /// 있으면 재진입 때 다시 불러온다.
  void onHomeEntry() {
    if (_disposed) return;
    if (state.popularError) _fetchPopularPostings();
  }

  void updateSelectedChips(String label) {
    state = state.copyWith(
      selectedCategories: toggleJobCategorySelection(
        state.selectedCategories,
        label,
      ),
    );
    _fetchPopularPostings();
  }

  /// '직군 선택' 바텀시트에서 [적용하기] — 고른 직군으로 바꾸고 안내 토스트를
  /// 띄운다(디자인 '필터_적용완료'). 비어 있으면 '전체'.
  void applySelectedCategories(Set<JobCategory> categories) {
    if (_disposed) return;
    final ordered = JobCategory.values.where(categories.contains).toSet();
    if (!setEquals(ordered, state.selectedCategories)) {
      state = state.copyWith(selectedCategories: ordered);
      _fetchPopularPostings();
    } else if (state.popularError) {
      // 같은 직군을 다시 적용해도 오류 화면이면 다시 불러온다.
      _fetchPopularPostings();
    }
    if (ordered.isNotEmpty) {
      final labels = ordered.map((c) => c.label).join(', ');
      showHapHapToast(
        HapHapToastVisuals(message: '$labels 직군의 공고를 볼 수 있어요', isAlarm: false),
      );
    }
  }

  Future<void> refresh() async {
    if (_disposed) return;
    await Future.wait([
      _fetchBannerList(),
      _userSectionRefresh ?? refreshUserSections(),
      refreshPopularPostings(),
    ]);
  }

  /// 화면 또는 앱으로 돌아오면 기존 목록을 표시한 채 갱신한다.
  Future<void> refreshUserSections() async {
    if (_disposed || _userSectionRefresh != null) return;
    _userSectionRefresh = Future.wait([
      _fetchMyApplications(),
      _fetchRecentViews(),
    ]).then((_) {});
    try {
      await _userSectionRefresh;
    } finally {
      _userSectionRefresh = null;
      if (!_disposed && state.initialUserSectionsLoading) {
        state = state.copyWith(initialUserSectionsLoading: false);
      }
    }
  }
}
