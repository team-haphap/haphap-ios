import '../json_read.dart';

/// `GET /api/v1/pass-cards` 응답 항목. Android `PassCardStorageResponseDto.kt`에 대응.
class PassCardStorageItemResponseDto {
  const PassCardStorageItemResponseDto({
    required this.registrationId,
    required this.companyName,
    required this.companyLogoImageUrl,
    required this.title,
    required this.category,
  });

  factory PassCardStorageItemResponseDto.fromJson(Map<String, dynamic> json) {
    return PassCardStorageItemResponseDto(
      registrationId: readInt(json['registrationId']),
      companyName: readString(json['companyName']),
      companyLogoImageUrl: readString(json['companyLogoImageUrl']),
      title: readString(json['title']),
      category: readString(json['category']),
    );
  }

  final int registrationId;
  final String companyName;
  final String companyLogoImageUrl;
  final String title;
  final String category;
}

class PassCardStorageResponseDto {
  const PassCardStorageResponseDto({required this.cards, required this.isLast});

  factory PassCardStorageResponseDto.fromJson(Map<String, dynamic> json) {
    return PassCardStorageResponseDto(
      cards: readObjectList(
        json['cards'],
      ).map(PassCardStorageItemResponseDto.fromJson).toList(),
      isLast: readBool(json['isLast'], true),
    );
  }

  final List<PassCardStorageItemResponseDto> cards;
  final bool isLast;
}

/// `GET /api/v1/pass-cards/{registrationId}` 응답.
class PassCardDetailResponseDto {
  const PassCardDetailResponseDto({
    required this.registrationId,
    required this.userName,
    required this.companyName,
    required this.companyCardLogoImageUrl,
    required this.title,
    required this.cardImageUrl,
    required this.stageName,
    required this.availableStages,
  });

  factory PassCardDetailResponseDto.fromJson(Map<String, dynamic> json) {
    return PassCardDetailResponseDto(
      registrationId: readInt(json['registrationId']),
      userName: readString(json['userName']),
      companyName: readString(json['companyName']),
      companyCardLogoImageUrl: readString(json['companyCardLogoImageUrl']),
      title: readString(json['title']),
      cardImageUrl: readString(json['cardImageUrl']),
      stageName: readString(json['stageName']),
      availableStages: readObjectList(
        json['availableStages'],
      ).map(PassCardStageResponseDto.fromJson).toList(),
    );
  }

  final int registrationId;
  final String userName;
  final String companyName;
  final String companyCardLogoImageUrl;
  final String title;
  final String cardImageUrl;
  final String stageName;
  final List<PassCardStageResponseDto> availableStages;
}

class PassCardStageResponseDto {
  const PassCardStageResponseDto({
    required this.registrationId,
    required this.stageName,
    required this.orderIndex,
  });

  factory PassCardStageResponseDto.fromJson(Map<String, dynamic> json) {
    return PassCardStageResponseDto(
      registrationId: readInt(json['registrationId']),
      stageName: readString(json['stageName']),
      orderIndex: readInt(json['orderIndex']),
    );
  }

  final int registrationId;
  final String stageName;
  final int orderIndex;
}

/// `GET /api/v1/pass-cards/unconfirmed` 응답 중 앱 시작에 필요한 필드.
class PassCardUnconfirmedItemDto {
  const PassCardUnconfirmedItemDto({
    required this.registrationId,
    required this.approvedAt,
    required this.confirmed,
  });

  factory PassCardUnconfirmedItemDto.fromJson(Map<String, dynamic> json) =>
      PassCardUnconfirmedItemDto(
        registrationId: readInt(json['registrationId']),
        approvedAt: DateTime.tryParse(readString(json['approvedAt'])),
        confirmed: readBool(json['confirmed'], true),
      );

  final int registrationId;
  final DateTime? approvedAt;
  final bool confirmed;

  static List<PassCardUnconfirmedItemDto> listFromJson(
    Map<String, dynamic> json,
  ) => readObjectList(
    json['passCards'],
  ).map(PassCardUnconfirmedItemDto.fromJson).toList();
}
