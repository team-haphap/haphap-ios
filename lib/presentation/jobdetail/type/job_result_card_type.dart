/// Android `JobResultCardType.kt`에 대응.
enum JobResultCardType {
  pass('assets/images/jobdetail/img_jd_1.png', '합격했어요'),
  fail('assets/images/jobdetail/img_jd_2.png', '불합격했어요'),
  pending('assets/images/jobdetail/img_jd_3.png', '아직 몰라요');

  const JobResultCardType(this.imageAsset, this.label);

  final String imageAsset;
  final String label;
}
