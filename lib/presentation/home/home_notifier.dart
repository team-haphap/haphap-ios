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
    this.bannerList = const [],
    this.selectedCategories = const {},
    this.myApplicationCardList = const [],
    this.recentJobCardList = const [],
    this.popularJobCardList = const [],
    this.isPopularJobError = false,
  });

  final List<HomeBannerModel> bannerList;

  /// 비어있으면 "전체" 선택을 의미한다.
  final Set<JobCategory> selectedCategories;
  final List<MyApplicationCardModel> myApplicationCardList;
  final List<RecentJobCardModel> recentJobCardList;
  final List<PopularJobCardModel> popularJobCardList;

  /// Android `isPopularJobError` — 인기 공고 조회 실패 여부.
  final bool isPopularJobError;

  /// Android `CategoryChipState.queryCategoryList`에 대응 — "전체"면 null.
  List<String>? get queryCategoryList => selectedCategories.isEmpty
      ? null
      : selectedCategories.map((c) => c.label).toList();

  HomeState copyWith({
    List<HomeBannerModel>? bannerList,
    Set<JobCategory>? selectedCategories,
    List<MyApplicationCardModel>? myApplicationCardList,
    List<RecentJobCardModel>? recentJobCardList,
    List<PopularJobCardModel>? popularJobCardList,
    bool? isPopularJobError,
  }) {
    return HomeState(
      bannerList: bannerList ?? this.bannerList,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      myApplicationCardList:
          myApplicationCardList ?? this.myApplicationCardList,
      recentJobCardList: recentJobCardList ?? this.recentJobCardList,
      popularJobCardList: popularJobCardList ?? this.popularJobCardList,
      isPopularJobError: isPopularJobError ?? this.isPopularJobError,
    );
  }
}

/// Android `HomeViewModel.kt`에 대응.
class HomeNotifier extends AutoDisposeNotifier<HomeState> {
  @override
  HomeState build() {
    Future.microtask(_fetchAll);
    return const HomeState();
  }

  void _fetchAll() {
    _fetchBannerList();
    _fetchPopularPostings();
  }

  Future<void> _fetchBannerList() async {
    final result = await ref.read(homeRepositoryProvider).getBannerList();
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(bannerList: value);
      case Err(:final error):
        debugPrint('배너 목록 조회 실패: $error');
    }
  }

  Future<void> _fetchMyApplications() async {
    final result = await ref.read(homeRepositoryProvider).getMyApplications();
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(myApplicationCardList: value);
      case Err(:final error):
        debugPrint('내 지원 조회 실패: $error');
    }
  }

  Future<void> _fetchRecentViews() async {
    final result = await ref.read(homeRepositoryProvider).getRecentViews();
    switch (result) {
      case Ok(:final value):
        state = state.copyWith(recentJobCardList: value);
      case Err(:final error):
        debugPrint('최근 조회한 공고 조회 실패: $error');
    }
  }

  Future<void> _fetchPopularPostings() async {
    final categoryParam = state.queryCategoryList;
    final result = await ref
        .read(homeRepositoryProvider)
        .getPopularPostings(categoryParam);
    switch (result) {
      case Ok(:final value):
        // 응답 도중 칩이 바뀌었으면 이전 요청 결과는 버린다.
        if (listEquals(state.queryCategoryList, categoryParam)) {
          state = state.copyWith(
            popularJobCardList: value,
            isPopularJobError: false,
          );
        }
      case Err(:final error):
        debugPrint('인기 공고 조회 실패: $error');
        // Android `HomeErrorComponent` — 네트워크가 안 될 때 빈 목록 대신
        // "네트워크 연결을 확인해주세요" 상태를 보여준다.
        if (listEquals(state.queryCategoryList, categoryParam)) {
          state = state.copyWith(
            popularJobCardList: const [],
            isPopularJobError: true,
          );
        }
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
  void refreshUserSections() {
    _fetchMyApplications();
    _fetchRecentViews();
  }
}
