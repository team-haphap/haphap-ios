import 'range_model.dart';

/// Android `RelatedKeywordItemModel.kt`에 대응.
class RelatedKeywordItemModel {
  const RelatedKeywordItemModel({
    required this.id,
    required this.text,
    required this.highlightLength,
  });

  final int id;
  final String text;
  final RangeModel highlightLength;
}
