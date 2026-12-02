/// Android `MyApplicationFilter.kt`에 대응. 서버 `filter` 쿼리 값.
enum MyApplicationFilter {
  all('ALL'),
  inProgress('IN_PROGRESS'),
  closed('ALL_CLOSED');

  const MyApplicationFilter(this.filterValue);

  final String filterValue;
}

/// Android `MyApplicationListModel.kt`에 대응.
class MyApplicationListModel {
  const MyApplicationListModel({
    required this.inProgressCount,
    required this.closedCount,
    required this.applicationList,
  });

  final int inProgressCount;
  final int closedCount;
  final List<MyApplicationModel> applicationList;
}

/// Android `MyApplicationModel.kt`에 대응.
class MyApplicationModel {
  const MyApplicationModel({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.logoImageUrl,
    required this.currentStage,
    required this.isClosed,
    required this.result,
  });

  final int postingId;
  final String companyName;
  final String title;
  final String logoImageUrl;
  final String currentStage;
  final bool isClosed;
  final String result;
}
