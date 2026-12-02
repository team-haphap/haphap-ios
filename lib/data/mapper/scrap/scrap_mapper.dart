import '../../model/scrap/scrap_model.dart';
import '../../remote/dto/scrap/scrap_dto.dart';

/// Android `ScrapMapper.kt`에 대응.
extension ScrapItemResponseDtoMapper on ScrapItemResponseDto {
  ScrapModel toModel() => ScrapModel(
    postingId: postingId,
    logoImageUrl: logoImageUrl,
    companyName: companyName,
    category: category,
    title: title,
  );
}
