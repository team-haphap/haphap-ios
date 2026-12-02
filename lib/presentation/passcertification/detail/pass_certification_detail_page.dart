import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/extensions/no_ripple_clickable.dart';
import '../../../core/image/image_picking.dart';
import '../../../core/type/button_type.dart';
import '../../../core/widgets/button/haphap_basic_button.dart';
import '../../../core/widgets/error/haphap_error_view.dart';
import '../../../core/widgets/image/url_image.dart';
import '../../../core/widgets/toast/toast_bottom_inset.dart';
import '../../../core/widgets/topbar/haphap_text_top_bar.dart';
import '../../passcard/detail/pass_card_detail_page.dart';
import '../../register/model/register_proof_image_model.dart';
import '../../register/widgets/register_dashed_box.dart';
import 'pass_certification_detail_notifier.dart';

const _imageSize = 100.0;

/// 반려 인증 확인·재제출 (Android `PassCertificationDetailScreen.kt`에 대응).
/// 제출에 성공하면 `true`를 돌려주며 닫힌다(목록이 완료 화면을 띄운다).
class PassCertificationDetailPage extends ConsumerWidget {
  const PassCertificationDetailPage({super.key, required this.registrationId});

  final int registrationId;

  Future<void> _addImages(
    BuildContext context,
    WidgetRef ref,
    int remaining,
  ) async {
    if (remaining <= 0) return;
    final files = await pickImagesWithSourceSheet(context, maxCount: remaining);
    if (files.isEmpty || !context.mounted) return;
    ref
        .read(passCertificationDetailProvider(registrationId).notifier)
        .onImagesPicked([
          for (final file in files)
            PickedProofImage(
              path: file.path,
              name: file.name,
              sizeBytes: file.sizeBytes,
            ),
        ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = passCertificationDetailProvider(registrationId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final certification = state.certification;

    ref.listen(provider.select((s) => s.isSubmitted), (previous, next) {
      if (next && previous != true) Navigator.of(context).pop(true);
    });

    ref.listen(provider, (previous, next) {
      if (next.isLoaded &&
          !next.isError &&
          next.certification.status == 'APPROVED' &&
          previous?.certification.status != 'APPROVED') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PassCardDetailPage(
              registrationId: registrationId,
              isCelebration: true,
            ),
          ),
        );
      }
    });
    final isRejected =
        state.isLoaded && !state.isError && certification.status == 'REJECTED';

    return PopScope(
      // 제출 중에는 밀어서 뒤로 가기도 막는다.
      canPop: !state.isSubmitting,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HapHapTextTopBar(
                text: isRejected ? '합격 인증 재제출' : '합격 인증',
                onBackClick: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: state.isError
                    ? const HapHapErrorView(topPadding: 100)
                    : !state.isLoaded
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 36),
                            _InfoSection(
                              companyName: certification.companyName,
                              title: certification.title,
                              stageName: certification.stageName,
                              submittedDate: certification.submittedDate,
                            ),
                            const SizedBox(height: 24),
                            if (isRejected)
                              _RejectReason(reason: certification.rejectReason)
                            else if (certification.status != 'APPROVED')
                              Text(
                                '합격 인증을 심사 중이에요.',
                                style: AppTextStyles.bodySemiBold14.copyWith(
                                  color: AppColors.gray600,
                                ),
                              ),
                            const SizedBox(height: 24),
                            if (state.isResubmitMode)
                              _AddImageSection(
                                images: state.newImages,
                                validCount: state.validImageCount,
                                onAddImageClick: () => _addImages(
                                  context,
                                  ref,
                                  state.remainingImageCount,
                                ),
                                onDeleteImageClick: notifier.onDeleteImageClick,
                              )
                            else
                              _SubmittedImageSection(
                                imageUrls: certification.imageUrls,
                              ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
              ),
              if (isRejected && !state.isResubmitMode) ...[
                const SizedBox(height: 15),
                const _Notice(),
              ],
              if (notifier.canStartResubmit)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: ToastBottomInset(
                    child: HapHapBasicButton(
                      text: state.isResubmitMode ? '다시 제출하기' : '인증자료 제출하기',
                      textStyle: AppTextStyles.bodyBold18,
                      colorType: HapHapButtonTypePrimary(
                        enabled: state.isResubmitMode
                            ? state.isResubmitEnabled
                            : notifier.canStartResubmit,
                      ),
                      onClick: state.isResubmitMode
                          ? notifier.onResubmitClick
                          : notifier.onSubmitClick,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.companyName,
    required this.title,
    required this.stageName,
    required this.submittedDate,
  });

  final String companyName;
  final String title;
  final String stageName;
  final String submittedDate;

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.bodySemiBold14.copyWith(
      color: AppColors.gray700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          companyName,
          style: AppTextStyles.bodySemiBold14.copyWith(
            color: AppColors.gray400,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: AppTextStyles.titleBold26.copyWith(color: AppColors.gray800),
        ),
        const SizedBox(height: 12),
        _InfoRow(
          label: '전형',
          child: Text(stageName, style: valueStyle),
        ),
        _InfoRow(
          label: '등록한 결과',
          child: Text('합격', style: valueStyle),
        ),
        _InfoRow(
          label: '인증 상태',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.subRed2,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '반려',
              style: AppTextStyles.bodySemiBold14.copyWith(
                color: AppColors.subRed,
              ),
            ),
          ),
        ),
        _InfoRow(
          label: '제출일',
          hasDivider: false,
          child: Text(submittedDate, style: valueStyle),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.child,
    this.hasDivider = true,
  });

  final String label;
  final Widget child;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: hasDivider
            ? const Border(bottom: BorderSide(color: AppColors.gray100))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: AppTextStyles.bodyBold14.copyWith(
                color: AppColors.gray400,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: child),
        ],
      ),
    );
  }
}

class _RejectReason extends StatelessWidget {
  const _RejectReason({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.subRed2,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset('assets/icons/mypage/icn_alert_red_20.svg'),
              const SizedBox(width: 4),
              Text(
                '반려 사유',
                style: AppTextStyles.bodyBold14.copyWith(
                  color: AppColors.subRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (reason.trim().isNotEmpty) ...[
                  Text(
                    reason,
                    style: AppTextStyles.captionSemiBold12.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  '내용이 잘 보이는 이미지로 다시 제출해주세요',
                  style: AppTextStyles.captionRegular10.copyWith(
                    color: AppColors.gray500,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({this.trailing});

  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '제출한 이미지',
            style: AppTextStyles.bodySemiBold16.copyWith(
              color: AppColors.gray900,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: AppTextStyles.bodyBold14.copyWith(color: AppColors.gray600),
          ),
      ],
    );
  }
}

class _SubmittedImageSection extends StatelessWidget {
  const _SubmittedImageSection({required this.imageUrls});

  final List<String> imageUrls;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final url in imageUrls)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: UrlImage(
                  url: url,
                  width: _imageSize,
                  height: _imageSize,
                  fit: BoxFit.cover,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _AddImageSection extends StatelessWidget {
  const _AddImageSection({
    required this.images,
    required this.validCount,
    required this.onAddImageClick,
    required this.onDeleteImageClick,
  });

  final List<RegisterProofImageModel> images;
  final int validCount;
  final VoidCallback onAddImageClick;
  final ValueChanged<String> onDeleteImageClick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(trailing: '$validCount/$maxProofImageCount'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final image in images)
              _AddedImage(
                key: ValueKey(image.path),
                image: image,
                onDeleteClick: () => onDeleteImageClick(image.path),
              ),
            if (images.length < maxProofImageCount)
              NoRippleClickable(
                onTap: onAddImageClick,
                child: RegisterDashedBox(
                  width: _imageSize,
                  height: _imageSize,
                  radius: 6,
                  gap: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/register/icn_file_add_42.svg',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '사진 추가',
                        style: AppTextStyles.captionSemiBold12.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '최대 $maxProofImageCount장, 이미지당 10MB까지 가능해요.\n'
          '반려된 이미지가 한달동안 수정되지 않으면 등록이 취소돼요.',
          style: AppTextStyles.captionMedium12.copyWith(
            color: AppColors.gray300,
          ),
        ),
      ],
    );
  }
}

class _AddedImage extends StatelessWidget {
  const _AddedImage({
    super.key,
    required this.image,
    required this.onDeleteClick,
  });

  final RegisterProofImageModel image;
  final VoidCallback onDeleteClick;

  @override
  Widget build(BuildContext context) {
    final isUploading = image.isValid && !image.isUploaded;
    return Container(
      width: _imageSize,
      height: _imageSize,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.gray200),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(image.path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: AppColors.gray50),
          ),
          if (!image.isValid) ...[
            const ColoredBox(color: AppColors.dim20),
            Center(
              child: SvgPicture.asset(
                'assets/icons/mypage/icn_alert_red_48.svg',
              ),
            ),
          ],
          if (isUploading)
            const ColoredBox(
              color: AppColors.dim20,
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDeleteClick,
              child: SizedBox(
                width: 32,
                height: 32,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3, right: 2),
                    child: SvgPicture.asset(
                      'assets/icons/mypage/icn_delete_circle_17.svg',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset('assets/icons/mypage/icn_info_20.svg'),
        const SizedBox(width: 4),
        Text(
          '인증 반려는 전형 불합격을 의미하지 않아요.',
          style: AppTextStyles.bodySemiBold14.copyWith(
            color: AppColors.gray300,
          ),
        ),
      ],
    );
  }
}
