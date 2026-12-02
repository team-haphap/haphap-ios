import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/type/button_type.dart';
import '../../core/widgets/button/haphap_basic_button.dart';
import '../../core/widgets/modal/haphap_dialog.dart';
import '../../core/widgets/toast/haphap_toast_trigger.dart';
import '../../core/widgets/toast/haphap_toast_visuals.dart';
import '../../core/widgets/toast/toast_bottom_inset.dart';
import '../jobdetail/job_detail_page.dart';
import '../jobdetail/job_detail_riverpod.dart';
import '../navigation/navigation_riverpod.dart';
import 'model/register_proof_image_model.dart';
import 'passcard/register_pass_card_page.dart';
import 'register_notifier.dart';
import 'register_riverpod.dart';
import 'register_side_effect.dart';
import 'register_ui_state.dart';
import 'sections/register_confirm_section.dart';
import 'sections/register_fifth_section.dart';
import 'sections/register_first_section.dart';
import 'sections/register_pass_proof_section.dart';
import 'sections/register_second_section.dart';
import 'sections/register_third_section.dart';
import 'type/register_step.dart';
import 'widgets/register_progress_bar.dart';
import 'widgets/register_top_bar.dart';

/// Android `RegisterScreen.kt`에 대응.
class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key, this.jobId});

  /// JobDetail의 "등록하기"로 상세 위에 띄운 경우에만 값이 있고, 하단 탭으로
  /// 들어오면 null.
  final int? jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = registerProvider(jobId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    ref.listen(provider, (previous, next) {
      final effect = next.sideEffect;
      if (effect != null && effect != previous?.sideEffect) {
        notifier.consumeSideEffect();
        _handleSideEffect(context, ref, effect);
      }

      if (next.isChangeModalVisible && previous?.isChangeModalVisible != true) {
        showHapHapDialog(
          context: context,
          content: '이전에 등록한 결과가 있습니다.\n선택한 결과로 변경할까요?',
          showIcon: true,
          onConfirmClick: () {
            Navigator.of(context).pop();
            notifier.onChangeModalConfirmClick();
          },
        ).then((_) {
          if (ref.read(provider).isChangeModalVisible) {
            notifier.onChangeModalCancelClick();
          }
        });
      }
    });

    // iOS 밀어서 뒤로 가기도 상단 뒤로 가기와 같게 — 첫 단계에서만 화면을
    // 닫고, 그 외에는 이전 단계로(등록 요청 중에는 막음).
    final canPopRoute =
        state.step == RegisterStep.selectProcess &&
        state.registerUiState is! RegisterUiStateLoading;
    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) notifier.onBackClick();
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        bottomNavigationBar: SafeArea(
          top: false,
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ToastBottomInset(
                child: HapHapBasicButton(
                  text: state.step.buttonText,
                  textStyle: AppTextStyles.bodyBold18,
                  colorType: HapHapButtonTypePrimary(
                    enabled: state.isButtonEnabled,
                  ),
                  onClick: notifier.onNextClick,
                ),
              ),
            ),
          ),
        ),
        // 공고 상세 위에 따로 띄울 때도 상단바가 노치 아래로 내려가도록 한다
        // (탭 안에서는 NavigationPage의 SafeArea가 이미 처리해 영향 없음).
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (state.step.isTopBarVisible)
                RegisterTopBar(
                  onBackClick: () => _onTopBarBackClick(context, ref, notifier),
                ),
              if (state.step.progress case final progress?)
                RegisterProgressBar(
                  progress: progress,
                  totalSteps: RegisterStep.progressStepCount,
                ),
              Expanded(child: _buildStep(context, state, notifier)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    RegisterState state,
    RegisterNotifier notifier,
  ) {
    return switch (state.step) {
      RegisterStep.selectProcess => RegisterFirstSection(
        announceList: state.announceList,
        selectedAnnounce: state.selectedAnnounce,
        onAnnounceSelected: notifier.onAnnounceSelected,
        processList: state.processList,
        processListUiState: state.processListUiState,
        selectedProcessId: state.registerInfo.stageId,
        onProcessSelected: notifier.onProcessSelected,
      ),
      RegisterStep.result => RegisterSecondSection(
        selectedResult: state.selectedResult,
        onResultSelected: notifier.onResultSelected,
      ),
      RegisterStep.contact => RegisterThirdSection(
        contactDate: state.registerInfo.contactedDate,
        onDateSelected: notifier.onDateSelected,
        contactTime: state.registerInfo.contactedTime,
        onTimeSelected: notifier.onTimeSelected,
        selectedChannels: state.registerInfo.contactedMethod,
        onChannelToggled: notifier.onChannelToggled,
      ),
      RegisterStep.passProof => RegisterPassProofSection(
        images: state.proofImages,
        validCount: state.uploadedProofImageCount,
        onAddImageClick: notifier.onAddImageClick,
        onRemoveImage: notifier.onRemoveImage,
      ),
      RegisterStep.confirm => RegisterConfirmSection(
        recruitName: state.selectedAnnounce?.text ?? '',
        recruitProcess: _selectedProcessText(state),
        selectedResult: state.selectedResult,
        contactDate: state.registerInfo.contactedDate,
        contactTime: state.registerInfo.contactedTime,
        proofImagePaths: [for (final e in state.confirmedProofImages) e.path],
        isAlarmAgreed: state.registerInfo.alarmEnabled,
        onAlarmAgreeToggled: notifier.onAlarmAgreeToggled,
        isTermAgreed: state.registerInfo.anonymous,
        onTermAgreeToggled: notifier.onTermAgreeToggled,
        onInquiryClick: _openInquiryMail,
      ),
      RegisterStep.complete => const RegisterFifthSection(),
    };
  }

  /// [문의하기] — 기기 메일 앱으로 haphapkr@gmail.com 앞 새 메일.
  Future<void> _openInquiryMail() async {
    final uri = Uri(scheme: 'mailto', path: _inquiryEmail);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      showHapHapToast(
        const HapHapToastVisuals(
          message: '메일 앱을 열 수 없어요. $_inquiryEmail 로 문의해주세요.',
          isAlarm: false,
        ),
      );
    }
  }

  String _selectedProcessText(RegisterState state) {
    for (final process in state.processList) {
      if (process.id == state.registerInfo.stageId) return process.text;
    }
    return '';
  }

  void _onTopBarBackClick(
    BuildContext context,
    WidgetRef ref,
    RegisterNotifier notifier,
  ) {
    if (notifier.onBackClick()) return;
    // 첫 단계 — Android `navigateBack`: 상세 위에 띄웠으면 상세로, 탭이면 홈으로.
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      ref.read(navigationProvider.notifier).leaveRegisterTab();
    }
  }

  void _handleSideEffect(
    BuildContext context,
    WidgetRef ref,
    RegisterSideEffect effect,
  ) {
    switch (effect) {
      case NavigateToHome():
        // 탭에서 들어왔으면 들어오기 전 탭으로 돌아간다(화면설계서 STEP6).
        Navigator.of(context).popUntil((route) => route.isFirst);
        ref.read(navigationProvider.notifier).leaveRegisterTab();
      case NavigateToJobDetail(:final jobId):
        // Android `popUpTo<JobDetail> { inclusive = true }` — 등록 화면과 이전
        // 상세를 닫고 새 상세로 바꾼다.
        // 닫히는 이전 상세가 애니메이션 동안 같은 상태를 잡고 있으므로,
        // 새 상세가 등록 결과를 다시 불러오도록 상태를 새로 만든다.
        ref.invalidate(jobDetailProvider(jobId));
        final navigator = Navigator.of(context);
        navigator.pop();
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => JobDetailPage(postingId: jobId)),
        );
      case OpenImagePicker(:final maxCount):
        _pickImages(context, ref, maxCount);
      case NavigateToPassCard(:final passCard):
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RegisterPassCardPage(passCard: passCard),
          ),
        );
    }
  }

  /// OS 기본 시트로 카메라/사진 보관함을 고르게 한 뒤 고른 파일을 넘긴다.
  Future<void> _pickImages(
    BuildContext context,
    WidgetRef ref,
    int maxCount,
  ) async {
    final source = await showCupertinoModalPopup<ImageSource>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            child: const Text('사진 찍기'),
          ),
          CupertinoActionSheetAction(
            onPressed: () =>
                Navigator.of(sheetContext).pop(ImageSource.gallery),
            child: const Text('사진 보관함에서 선택'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('취소'),
        ),
      ),
    );
    if (source == null) return;

    final picker = ImagePicker();
    List<XFile> files;
    try {
      if (source == ImageSource.camera || maxCount <= 1) {
        final file = await picker.pickImage(source: source);
        files = file == null ? const [] : [file];
      } else {
        files = await picker.pickMultiImage(limit: maxCount);
      }
    } on PlatformException catch (e) {
      final denied = e.code.contains('access_denied');
      showHapHapToast(
        HapHapToastVisuals(
          message: !denied
              ? '이미지를 불러오지 못했어요. 다시 시도해주세요.'
              : source == ImageSource.camera
              ? '카메라 접근 권한이 필요해요. 설정에서 허용해주세요.'
              : '사진 접근 권한이 필요해요. 설정에서 허용해주세요.',
          isAlarm: false,
        ),
      );
      return;
    } catch (_) {
      showHapHapToast(
        const HapHapToastVisuals(
          message: '이미지를 불러오지 못했어요. 다시 시도해주세요.',
          isAlarm: false,
        ),
      );
      return;
    }
    if (files.isEmpty) return;

    final picked = <PickedProofImage>[];
    for (final file in files) {
      int? size;
      try {
        size = await file.length();
      } catch (_) {
        size = null;
      }
      picked.add(
        PickedProofImage(path: file.path, name: file.name, sizeBytes: size),
      );
    }
    if (!context.mounted) return;
    ref.read(registerProvider(jobId).notifier).onImagesPicked(picked);
  }
}

const _inquiryEmail = 'haphapkr@gmail.com';
