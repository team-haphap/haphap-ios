import 'range_model.dart';

/// Android `SearchAutoCompleteItemModel.kt`에 대응.
class SearchAutoCompleteItemModel {
  const SearchAutoCompleteItemModel({
    required this.id,
    required this.imageUrl,
    required this.text,
    required this.highlightLength,
  });

  final int id;
  final String imageUrl;
  final String text;
  final RangeModel highlightLength;
}
