import 'related_keyword_item_model.dart';
import 'search_auto_complete_item_model.dart';

/// Android `SearchingModel.kt`에 대응.
class SearchingModel {
  const SearchingModel({
    required this.relatedPostings,
    required this.relatedKeywords,
  });

  final List<SearchAutoCompleteItemModel> relatedPostings;
  final List<RelatedKeywordItemModel> relatedKeywords;
}
