/// 히어로 배너 (최대 5개). 서버가 내려주는 건 이미지 한 장뿐 — 문구는 이미지에 포함되어 있다.
class HomeBannerEntity {
  const HomeBannerEntity({required this.id, required this.imageUrl});

  final int id;
  final String imageUrl;
}
