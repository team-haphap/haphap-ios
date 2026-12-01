import 'range_model.dart';

/// Android `RelatedKeywordItemModel.kt`에 대응.
class RelatedKeywordItemModel {
  const RelatedKeywordItemModel({
    required this.id,
    required this.text,
    required this.highlights,
  });

  final int id;
  final String text;

  /// 파랗게 강조할 구간들(서버 highlightRanges 전체).
  final List<RangeModel> highlights;
}
