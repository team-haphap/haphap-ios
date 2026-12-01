import 'range_model.dart';

/// Android `SearchAutoCompleteItemModel.kt`에 대응.
class SearchAutoCompleteItemModel {
  const SearchAutoCompleteItemModel({
    required this.id,
    required this.imageUrl,
    required this.text,
    required this.highlights,
  });

  final int id;
  final String imageUrl;
  final String text;

  /// 파랗게 강조할 구간들(서버 highlightRanges 전체).
  final List<RangeModel> highlights;
}
