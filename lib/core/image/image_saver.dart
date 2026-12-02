import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';

const _albumName = 'HapHap';
Future<void> _saveTail = Future.value();
var _saveSequence = 0;

/// Android `ImageSaver.kt` + `GalleryStoragePermissionHandler.kt`에 대응 —
/// 위젯을 PNG로 캡처해서 기기 사진첩(HapHap 앨범)에 저장한다.
class ImageSaver {
  const ImageSaver();

  /// 사진첩 저장 권한이 있으면 true. 없으면 요청하고 그 결과를 반환한다.
  Future<bool> requestAccess() async {
    if (await Gal.hasAccess(toAlbum: true)) return true;
    return Gal.requestAccess(toAlbum: true);
  }

  /// 탭한 순간의 카드를 캡처하고 권한 확인과 사진첩 쓰기는 순차 처리한다.
  Future<bool> saveToGallery(
    RenderRepaintBoundary boundary, {
    required double pixelRatio,
  }) {
    final name =
        'haphap_passcard_${DateTime.now().microsecondsSinceEpoch}_${++_saveSequence}';
    final capture = boundary.toImage(pixelRatio: pixelRatio);
    final previous = _saveTail;
    final save = () async {
      final image = await capture;
      try {
        await previous;
        if (!await requestAccess()) return false;
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) throw StateError('이미지 인코딩 실패');
        await Gal.putImageBytes(
          byteData.buffer.asUint8List(),
          album: _albumName,
          name: name,
        );
        return true;
      } finally {
        image.dispose();
      }
    }();
    _saveTail = Future.wait<void>([
      previous,
      save.then<void>((_) {}, onError: (Object _, StackTrace _) {}),
    ]).then((_) {});
    return save;
  }
}
