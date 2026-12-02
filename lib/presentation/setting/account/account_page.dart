import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/circular_progress_indicator/haphap_circular_progress_indicator.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../data/model/account/account_model.dart';
import '../widgets/setting_top_bar.dart';
import 'account_riverpod.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SettingTopBar(
                title: '계정 정보',
                onBackClick: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: account.when(
                loading: () => const HapHapCircularProgressIndicator(),
                error: (_, _) => Column(
                  children: [
                    const Expanded(child: HapHapErrorView(center: true)),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: HapHapBasicButton(
                        text: '다시 시도',
                        textStyle: AppTextStyles.bodySemiBold14,
                        colorType: const HapHapButtonTypePrimary(),
                        onClick: () => ref.invalidate(accountProvider),
                      ),
                    ),
                  ],
                ),
                data: (value) => _AccountContent(account: value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountContent extends StatelessWidget {
  const _AccountContent({required this.account});
  final AccountModel account;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AccountField(
          label: '로그인 수단',
          value: account.provider.label,
          trailing: switch (account.provider) {
            AccountProvider.kakao => Image.asset(
              'assets/images/setting/kakao_account.png',
              width: 24,
              height: 24,
              cacheWidth: (24 * MediaQuery.devicePixelRatioOf(context)).ceil(),
              semanticLabel: '카카오',
            ),
            AccountProvider.apple => ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                width: 24,
                height: 24,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: -5,
                      top: -1,
                      width: 33,
                      height: 26,
                      child: Image.asset(
                        'assets/images/setting/apple_account.png',
                        fit: BoxFit.cover,
                        cacheWidth:
                            (33 * MediaQuery.devicePixelRatioOf(context))
                                .ceil(),
                        semanticLabel: '애플',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AccountProvider.unknown => null,
          },
        ),
        _AccountField(label: '이름', value: account.name),
        _AccountField(label: '이메일', value: account.email),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            '소셜 계정에서 제공받은 정보로,\n합합에서는 수정할 수 없어요.',
            style: AppTextStyles.bodySemiBold13.copyWith(
              color: AppColors.gray400,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AccountField extends StatelessWidget {
  const _AccountField({
    required this.label,
    required this.value,
    this.trailing,
  });
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 16),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.gray200)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            style: AppTextStyles.bodySemiBold14.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  value.isEmpty ? '-' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium14.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ),
            ),
            if (trailing != null)
              Padding(padding: const EdgeInsets.all(2), child: trailing),
          ],
        ),
      ],
    ),
  );
}
