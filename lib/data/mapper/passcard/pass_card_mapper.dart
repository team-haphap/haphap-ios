import '../../model/passcard/pass_card_model.dart';
import '../../remote/dto/passcard/pass_card_dto.dart';

/// Android `PassCardMapper.kt`에 대응.
extension PassCardStorageItemResponseDtoMapper
    on PassCardStorageItemResponseDto {
  PassCardStorageModel toModel() => PassCardStorageModel(
    id: registrationId,
    imageUrl: companyLogoImageUrl,
    companyName: companyName,
    category: category,
    title: title,
  );
}

extension PassCardDetailResponseDtoMapper on PassCardDetailResponseDto {
  PassCardDetailModel toModel() {
    final sortedStages = [...availableStages]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return PassCardDetailModel(
      id: registrationId,
      userName: userName,
      companyName: companyName,
      recruitName: title,
      logoUrl: companyCardLogoImageUrl,
      backgroundImageUrl: cardImageUrl,
      stageName: stageName,
      stages: sortedStages
          .map(
            (stage) => PassCardStageModel(
              registrationId: stage.registrationId,
              stageName: stage.stageName,
            ),
          )
          .toList(),
    );
  }
}
