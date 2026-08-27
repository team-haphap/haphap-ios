/// [기획, 디자인, 인사, 영업, 개발/데이터, 금융/보험] — Figma 카테고리 칩 순서.
enum JobCategory {
  planning('기획'),
  design('디자인'),
  hr('인사'),
  sales('영업'),
  devData('개발/데이터'),
  finance('금융/보험');

  const JobCategory(this.label);

  final String label;

  /// 서버는 카테고리를 한글 라벨 그대로 내려준다(Android도 동일하게 그대로 표시에 사용).
  static JobCategory fromLabel(String label) =>
      values.firstWhere((category) => category.label == label);
}

const jobCategoryAllLabel = '전체';

/// Android `CategoryChipState.toggle()`에 대응 — "전체"/카테고리 다중 선택 토글.
/// 비어있으면 "전체" 선택을 의미한다.
Set<JobCategory> toggleJobCategorySelection(
  Set<JobCategory> current,
  String label,
) {
  if (label == jobCategoryAllLabel) return const {};

  final category = JobCategory.fromLabel(label);
  if (current.isEmpty) return {category};
  if (current.contains(category)) {
    if (current.length == 1) return current;
    return {...current}..remove(category);
  }
  return {...current, category};
}
