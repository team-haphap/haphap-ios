import '../../../model/account/account_model.dart';

/// GET /api/v1/members/me/account (MemberAccountResponse).
class AccountResponseDto {
  const AccountResponseDto({
    required this.name,
    required this.email,
    required this.provider,
  });

  factory AccountResponseDto.fromJson(Map<String, dynamic> json) =>
      AccountResponseDto(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        provider: json['provider'] as String? ?? '',
      );

  final String name;
  final String email;
  final String provider;

  AccountModel toModel() => AccountModel(
    name: name,
    email: email,
    provider: switch (provider) {
      'KAKAO' => AccountProvider.kakao,
      'APPLE' => AccountProvider.apple,
      _ => AccountProvider.unknown,
    },
  );
}
