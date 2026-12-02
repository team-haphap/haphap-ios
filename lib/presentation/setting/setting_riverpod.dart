import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// 기기 기본 메일 앱의 작성 화면만 연다. 메일 발송은 사용자에게 맡긴다.
final supportMailLauncherProvider = Provider<Future<bool> Function()>(
  (_) =>
      () => launchUrl(
        Uri(scheme: 'mailto', path: 'haphapkr@gmail.com'),
        mode: LaunchMode.externalApplication,
      ),
);
