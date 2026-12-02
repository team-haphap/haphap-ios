import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../data/model/myapplication/my_application_model.dart';
import '../mypage/mypage_riverpod.dart';

/// Android `MyApplicationFilterType.kt`에 대응. 화면의 필터 칩.
enum MyApplicationFilterType {
  all('전체'),
  inProgress('전형 진행중'),
  closed('모든 전형 마감');

  const MyApplicationFilterType(this.label);

  final String label;

  MyApplicationFilter toFilter() => switch (this) {
    all => MyApplicationFilter.all,
    inProgress => MyApplicationFilter.inProgress,
    closed => MyApplicationFilter.closed,
  };
}

/// Android `MyApplicationContract.State`에 대응.
class MyApplicationState {
  const MyApplicationState({
    this.selectedFilters = const {MyApplicationFilterType.all},
    this.inProgressCount = 0,
    this.closedCount = 0,
    this.applicationList = const [],
    this.isLoaded = false,
    this.isError = false,
  });

  final Set<MyApplicationFilterType> selectedFilters;
  final int inProgressCount;
  final int closedCount;
  final List<MyApplicationModel> applicationList;
  final bool isLoaded;
  final bool isError;

  MyApplicationFilter get queryFilter => selectedFilters.length == 1
      ? selectedFilters.first.toFilter()
      : MyApplicationFilter.all;

  bool get isEmpty => isLoaded && !isError && applicationList.isEmpty;

  /// 화면설계서 필터 정책:
  /// - [전체]를 누르면 [전체]만 선택
  /// - 하나만 선택된 칩을 다시 누르면 그대로(최소 1개 유지)
  /// - 선택된 칩을 다시 누르면 해제
  /// - [전형 진행중]과 [모든 전형 마감]을 함께 고르면 [전체]로 전환
  Set<MyApplicationFilterType> toggled(MyApplicationFilterType filter) {
    if (filter == MyApplicationFilterType.all) {
      return const {MyApplicationFilterType.all};
    }
    if (selectedFilters.contains(filter)) {
      if (selectedFilters.length == 1) return selectedFilters;
      return {...selectedFilters}..remove(filter);
    }
    final next = {...selectedFilters}
      ..remove(MyApplicationFilterType.all)
      ..add(filter);
    if (next.containsAll(const [
      MyApplicationFilterType.inProgress,
      MyApplicationFilterType.closed,
    ])) {
      return const {MyApplicationFilterType.all};
    }
    return next;
  }

  String filterLabel(MyApplicationFilterType filter) => switch (filter) {
    MyApplicationFilterType.all => filter.label,
    MyApplicationFilterType.inProgress => '${filter.label} $inProgressCount',
    MyApplicationFilterType.closed => '${filter.label} $closedCount',
  };

  MyApplicationState copyWith({
    Set<MyApplicationFilterType>? selectedFilters,
    int? inProgressCount,
    int? closedCount,
    List<MyApplicationModel>? applicationList,
    bool? isLoaded,
    bool? isError,
  }) {
    return MyApplicationState(
      selectedFilters: selectedFilters ?? this.selectedFilters,
      inProgressCount: inProgressCount ?? this.inProgressCount,
      closedCount: closedCount ?? this.closedCount,
      applicationList: applicationList ?? this.applicationList,
      isLoaded: isLoaded ?? this.isLoaded,
      isError: isError ?? this.isError,
    );
  }
}

/// Android `MyApplicationViewModel.kt`에 대응.
class MyApplicationNotifier extends AutoDisposeNotifier<MyApplicationState> {
  var _request = 0;
  MyApplicationFilter? _loadedFilter;

  @override
  MyApplicationState build() {
    Future.microtask(() => _getMyApplicationList(state.queryFilter));
    return const MyApplicationState();
  }

  void onFilterClick(MyApplicationFilterType filter) {
    final next = state.toggled(filter);
    if (next.length == state.selectedFilters.length &&
        next.containsAll(state.selectedFilters)) {
      return;
    }
    state = state.copyWith(selectedFilters: next);
    final query = state.queryFilter;
    if (query == _loadedFilter && !state.isError) {
      // 이미 받은 목록과 같은 조건이면 진행 중인 요청만 무시한다.
      _request++;
      return;
    }
    _getMyApplicationList(query);
  }

  /// 공고 상세 등에서 돌아왔을 때 지금 조건으로 다시 불러온다.
  Future<void> refresh() => _getMyApplicationList(state.queryFilter);

  Future<void> _getMyApplicationList(MyApplicationFilter filter) async {
    final request = ++_request;
    final result = await ref
        .read(myPageRepositoryProvider)
        .getMyApplicationList(filter);
    if (request != _request) return;

    switch (result) {
      case Ok(:final value):
        _loadedFilter = filter;
        state = state.copyWith(
          inProgressCount: value.inProgressCount,
          closedCount: value.closedCount,
          applicationList: value.applicationList,
          isLoaded: true,
          isError: false,
        );
      case Err():
        _loadedFilter = null;
        state = state.copyWith(isLoaded: true, isError: true);
    }
  }
}

final myApplicationProvider =
    NotifierProvider.autoDispose<MyApplicationNotifier, MyApplicationState>(
      MyApplicationNotifier.new,
    );
