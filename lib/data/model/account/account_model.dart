enum AccountProvider {
  kakao('카카오'),
  apple('애플'),
  unknown('알 수 없음');

  const AccountProvider(this.label);
  final String label;
}

/// 닉네임이 아닌 소셜 가입 시 수집한 실제 이름과 이메일.
class AccountModel {
  const AccountModel({
    required this.name,
    required this.email,
    required this.provider,
  });

  final String name;
  final String email;
  final AccountProvider provider;
}
