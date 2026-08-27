import 'package:flutter/material.dart';

import '../../../core/widgets/image/url_image.dart';
import 'mypage_info_field.dart';

/// Android `MyPageProfileCard.kt`에 대응.
class MyPageProfileCard extends StatelessWidget {
  const MyPageProfileCard({
    super.key,
    required this.profileImage,
    required this.nickNameText,
    required this.emailText,
  });

  final String profileImage;
  final String nickNameText;
  final String emailText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 288 / 418,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/mypage/img_mypage.png',
                    fit: BoxFit.fill,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(81, 60, 81, 0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipOval(
                      child: UrlImage(url: profileImage, fit: BoxFit.cover),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 33),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyPageInfoField(
                          labelText: '닉네임',
                          iconAsset: 'assets/icons/common/icn_profile.svg',
                          contentText: nickNameText,
                        ),
                        const SizedBox(height: 12),
                        MyPageInfoField(
                          labelText: '이메일',
                          iconAsset: 'assets/icons/common/icn_mail.svg',
                          contentText: emailText,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
