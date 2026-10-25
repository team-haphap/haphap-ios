import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Android `google-services.json`과 같은 Firebase 프로젝트(haphap-a62a7)의
/// iOS 앱 설정.
///
/// `GoogleService-Info.plist`를 Xcode 프로젝트에 넣는 대신, 앱마다 다른
/// 값(API 키, App ID)만 `.env`에서 읽는다 — 카카오 키와 같은 방식.
/// 값이 비어 있으면 null을 돌려주고, 그 경우 푸시 기능만 꺼진 채로 앱은 돈다.
FirebaseOptions? haphapFirebaseOptions() {
  final apiKey = dotenv.env['FIREBASE_IOS_API_KEY'] ?? '';
  final appId = dotenv.env['FIREBASE_IOS_APP_ID'] ?? '';
  if (apiKey.isEmpty || appId.isEmpty) return null;

  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: '545796666079',
    projectId: 'haphap-a62a7',
    storageBucket: 'haphap-a62a7.firebasestorage.app',
    iosBundleId: 'org.sopt.haphap',
  );
}
