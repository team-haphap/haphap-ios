import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';

const _albumName = 'HapHap';

/// Android `ImageSaver.kt` + `GalleryStoragePermissionHandler.kt`에 대응 —
/// 위젯을 PNG로 캡처해서 기기 사진첩(HapHap 앨범)에 저장한다.
class ImageSaver {
  const ImageSaver();

  /// 사진첩 저장 권한이 있으면 true. 없으면 요청하고 그 결과를 반환한다.
  Future<bool> requestAccess() async {
    if (await Gal.hasAccess(toAlbum: true)) return true;
    return Gal.requestAccess(toAlbum: true);
  }

  /// [boundary]를 기기 픽셀 비율로 캡처해 PNG로 저장한다.
  Future<void> saveToGallery(
    RenderRepaintBoundary boundary, {
    required double pixelRatio,
  }) async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) throw StateError('이미지 인코딩 실패');

    await Gal.putImageBytes(
      byteData.buffer.asUint8List(),
      album: _albumName,
      name: 'haphap_passcard_${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
