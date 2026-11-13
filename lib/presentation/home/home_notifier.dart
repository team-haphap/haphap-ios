import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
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
    this.popularError = false,
    this.bannerList = const [],
    this.selectedCategories = const {},
    this.myApplicationCardList = const [],
    this.recentJobCardList = const [],
    this.popularJobCardList = const [],
  });

  final bool popularLoading;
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
    bool? popularError,
    List<HomeBannerModel>? bannerList,
    Set<JobCategory>? selectedCategories,
    List<MyApplicationCardModel>? myApplicationCardList,
    List<RecentJobCardModel>? recentJobCardList,
    List<PopularJobCardModel>? popularJobCardList,
  }) {
    return HomeState(
      popularLoading: popularLoading ?? this.popularLoading,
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
  bool _refreshing = false;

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
    final result = await ref.read(homeRepositoryProvider).getBannerList();
    if (_disposed) return;
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(bannerList: value);
      case Err(:final error):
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
            popularError: false,
          );
        }
      case Err(:final error):
        // Android `HomeErrorComponent` — 네트워크가 안 될 때 빈 목록 대신
        // "네트워크 연결을 확인해주세요" 상태를 보여준다.
        state = state.copyWith(popularLoading: false, popularError: true);
        debugPrint('인기 공고 조회 실패: $error');
    }
  }

  /// 탭 재진입 시 필터는 초기화하되 사용자 목록 캐시는 유지한다.
  ///
  /// 홈은 세션 동안 캐시되므로, 인기 공고가 실패 상태로 남아 있으면 재진입 때
  /// 다시 불러온다. 재시도 버튼이 없어서 이게 없으면 칩을 바꾸기 전까지 오류
  /// 화면이 계속 남는다.
  void resetCategoriesOnEntry() {
    if (_disposed) return;
    if (state.selectedCategories.isNotEmpty) {
      state = state.copyWith(selectedCategories: const {});
      _fetchPopularPostings();
    } else if (state.popularError) {
      _fetchPopularPostings();
    }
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

  /// Android는 `ON_RESUME`마다 호출한다 — 화면 복귀/앱 복귀 시 갱신.
  Future<void> refreshUserSections() async {
    if (_disposed || _refreshing) return;
    _refreshing = true;
    try {
      // 기존 목록은 유지한 채 백그라운드에서 두 영역을 갱신한다.
      await Future.wait([_fetchMyApplications(), _fetchRecentViews()]);
    } finally {
      _refreshing = false;
    }
  }
}
