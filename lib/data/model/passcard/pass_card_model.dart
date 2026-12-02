/// Android `PassCardStorageModel.kt`에 대응. 보관함 목록 항목.
class PassCardStorageModel {
  const PassCardStorageModel({
    required this.id,
    required this.imageUrl,
    required this.companyName,
    required this.category,
    required this.title,
  });

  /// 합격카드 registrationId.
  final int id;
  final String imageUrl;
  final String companyName;
  final String category;
  final String title;
}

/// Android `PassCardDetailModel.kt`에 대응 (+ 전형 칩용 [stages]).
class PassCardDetailModel {
  const PassCardDetailModel({
    required this.id,
    required this.userName,
    required this.companyName,
    required this.recruitName,
    required this.logoUrl,
    required this.backgroundImageUrl,
    required this.stageName,
    required this.stages,
  });

  final int id;
  final String userName;
  final String companyName;
  final String recruitName;
  final String logoUrl;
  final String backgroundImageUrl;
  final String stageName;

  /// 같은 공고에서 합격카드를 가진 전형 (전형 순서대로).
  final List<PassCardStageModel> stages;
}

class PassCardStageModel {
  const PassCardStageModel({
    required this.registrationId,
    required this.stageName,
  });

  final int registrationId;
  final String stageName;
}

class PassCardUnconfirmedModel {
  const PassCardUnconfirmedModel({
    required this.registrationId,
    required this.approvedAt,
    required this.confirmed,
  });

  final int registrationId;
  final DateTime approvedAt;
  final bool confirmed;
}
