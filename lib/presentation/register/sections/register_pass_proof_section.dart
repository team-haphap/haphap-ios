import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../model/register_proof_image_model.dart';
import '../widgets/register_dashed_box.dart';

/// STEP 4 합격 인증(합격일 때만). Android `RegisterPassProofSection.kt`에 대응.
class RegisterPassProofSection extends StatelessWidget {
  const RegisterPassProofSection({
    super.key,
    required this.images,
    required this.validCount,
    required this.onAddImageClick,
    required this.onRemoveImage,
  });

  final List<RegisterProofImageModel> images;
  final int validCount;
  final VoidCallback onAddImageClick;
  final ValueChanged<String> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: images.isEmpty
                    ? _EmptyAttach(onTap: onAddImageClick)
                    : _AttachedList(
                        images: images,
                        validCount: validCount,
                        onAddImageClick: onAddImageClick,
                        onRemoveImage: onRemoveImage,
                      ),
              ),
              const Spacer(),
              const SizedBox(height: 12),
              const _AttachGuide(),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyAttach extends StatelessWidget {
  const _EmptyAttach({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          '합격 인증을 남겨주세요!',
          style: AppTextStyles.bodyBold18.copyWith(color: AppColors.gray800),
        ),
        const SizedBox(height: 9),
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: Text(
            '합격 사실을 확인할 수 있는 결과 화면, 문자, 메일 등의 이미지를 첨부해주세요. (필수)',
            style: AppTextStyles.bodySemiBold14.copyWith(
              color: AppColors.gray400,
            ),
          ),
        ),
        const SizedBox(height: 25),
        NoRippleClickable(
          onTap: onTap,
          child: RegisterDashedBox(
            height: 203,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/register/icn_file_add_42.svg',
                  width: 42,
                  height: 42,
                ),
                const SizedBox(height: 6),
                Text(
                  '합격 인증 첨부',
                  style: AppTextStyles.bodySemiBold14.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '이미지 파일을 첨부해주세요',
                  style: AppTextStyles.captionRegular11.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '(최대 3개 첨부)',
                  style: AppTextStyles.captionRegular11.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AttachedList extends StatelessWidget {
  const _AttachedList({
    required this.images,
    required this.validCount,
    required this.onAddImageClick,
    required this.onRemoveImage,
  });

  final List<RegisterProofImageModel> images;
  final int validCount;
  final VoidCallback onAddImageClick;
  final ValueChanged<String> onRemoveImage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          '첨부된 이미지 ($validCount/$maxProofImageCount)',
          style: AppTextStyles.bodyBold18.copyWith(color: AppColors.gray800),
        ),
        const SizedBox(height: 13),
        NoRippleClickable(
          onTap: onAddImageClick,
          child: RegisterDashedBox(
            height: 77,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '이미지 추가',
                  style: AppTextStyles.bodySemiBold14.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '최대 3개까지 첨부 할 수 있습니다',
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final image in images) ...[
          const SizedBox(height: 12),
          _ProofImageRow(
            image: image,
            onRemove: () => onRemoveImage(image.path),
          ),
        ],
      ],
    );
  }
}

class _ProofImageRow extends StatelessWidget {
  const _ProofImageRow({required this.image, required this.onRemove});

  final RegisterProofImageModel image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final error = image.error;
    final uploading = image.isValid && image.imageId == null;
    return Container(
      height: 62,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.gray100)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 51,
              height: 51,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: AppColors.gray100),
                  if (error == null)
                    Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                      cacheWidth: 153,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (error != null)
                    Center(
                      child: SvgPicture.asset(
                        'assets/icons/register/icn_image_error_25.svg',
                        width: 25,
                        height: 25,
                      ),
                    ),
                  if (uploading)
                    const ColoredBox(
                      color: Color(0x66FFFFFF),
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.gray400,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  image.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySemiBold14.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                Text(
                  error?.message ?? image.sizeText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionMedium12.copyWith(
                    color: error == null ? AppColors.gray500 : AppColors.subRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NoRippleClickable(
            onTap: onRemove,
            child: SvgPicture.asset(
              'assets/icons/common/icn_delete.svg',
              width: 36,
              height: 36,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachGuide extends StatelessWidget {
  const _AttachGuide();

  static const _items = [
    '기업명, 공고명(직무), 합격자명, 전형단계가 반드시 보여야해요.',
    '다른 개인정보는 가려도 괜찮아요.',
    '한 장에 모든 정보가 안 담기면 여러 장을 첨부해주세요.',
    '각 이미지당 최대 10MB까지 업로드 가능해요.',
    'JPG, JPEG, PNG, HEIC 형식을 지원해요.',
  ];

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.captionRegular11.copyWith(
      color: AppColors.gray800,
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                'assets/icons/common/icn_alert.svg',
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  AppColors.gray400,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '첨부 가이드',
                style: AppTextStyles.captionBold12.copyWith(
                  color: AppColors.gray800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 16.5,
                    child: Text('•', textAlign: TextAlign.center, style: style),
                  ),
                  Expanded(child: Text(item, style: style)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
