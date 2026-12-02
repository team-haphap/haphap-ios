import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/toast/haphap_toast_trigger.dart';
import '../widgets/toast/haphap_toast_visuals.dart';

/// 고른 이미지 파일 한 장.
class PickedImageFile {
  const PickedImageFile({
    required this.path,
    required this.name,
    this.sizeBytes,
  });

  final String path;
  final String name;

  /// 읽지 못하면 null.
  final int? sizeBytes;
}

const _loadFailedMessage = '이미지를 불러오지 못했어요. 다시 시도해주세요.';

/// "사진 찍기 / 사진 보관함에서 선택" 시트를 띄우고 이미지를 고른다.
/// [maxCount]가 2 이상이고 보관함을 고르면 여러 장을 고를 수 있다.
/// 취소·권한 거부·오류면 빈 목록(권한 거부·오류는 토스트로 안내).
Future<List<PickedImageFile>> pickImagesWithSourceSheet(
  BuildContext context, {
  required int maxCount,
}) async {
  final source = await showCupertinoModalPopup<ImageSource>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      actions: [
        CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          child: const Text('사진 찍기'),
        ),
        CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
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
  if (source == null) return const [];

  final picker = ImagePicker();
  return _pick(source, () async {
    if (source == ImageSource.camera || maxCount <= 1) {
      final file = await picker.pickImage(source: source);
      return file == null ? const [] : [file];
    }
    return picker.pickMultiImage(limit: maxCount);
  });
}

/// 사진 보관함에서 한 장을 고른다. 용량을 줄이려고 크기·화질을 낮춰 저장한다.
Future<PickedImageFile?> pickSingleGalleryImage({
  double maxSide = 1080,
  int imageQuality = 85,
}) async {
  final picker = ImagePicker();
  final files = await _pick(ImageSource.gallery, () async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: imageQuality,
    );
    return file == null ? const [] : [file];
  });
  return files.isEmpty ? null : files.first;
}

Future<List<PickedImageFile>> _pick(
  ImageSource source,
  Future<List<XFile>> Function() pick,
) async {
  List<XFile> files;
  try {
    files = await pick();
  } on PlatformException catch (e) {
    final denied = e.code.contains('access_denied');
    _toast(
      !denied
          ? _loadFailedMessage
          : source == ImageSource.camera
          ? '카메라 접근 권한이 필요해요. 설정에서 허용해주세요.'
          : '사진 접근 권한이 필요해요. 설정에서 허용해주세요.',
    );
    return const [];
  } catch (_) {
    _toast(_loadFailedMessage);
    return const [];
  }

  final picked = <PickedImageFile>[];
  for (final file in files) {
    int? size;
    try {
      size = await file.length();
    } catch (_) {
      size = null;
    }
    picked.add(
      PickedImageFile(path: file.path, name: file.name, sizeBytes: size),
    );
  }
  return picked;
}

void _toast(String message) {
  showHapHapToast(HapHapToastVisuals(message: message, isAlarm: false));
}
