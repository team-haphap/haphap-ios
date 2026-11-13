import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/core/widgets/haphap_nav_bar.dart';
import 'package:haphap_ios/presentation/mypage/mypage_page.dart';
import 'package:haphap_ios/presentation/navigation/community_coming_soon_page.dart';
import 'package:haphap_ios/presentation/navigation/navigation_page.dart';
import 'package:haphap_ios/presentation/navigation/navigation_riverpod.dart';

void main() {
  testWidgets('community tab opens preparation screen rather than profile', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(navigationProvider.notifier).setTab(AppNavTab.my);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: NavigationPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CommunityComingSoonPage), findsOneWidget);
    expect(find.byType(MyPagePage), findsNothing);
    expect(find.text('커뮤니티를 준비하고 있어요'), findsOneWidget);
    expect(find.text('커뮤니티'), findsOneWidget);
    // 디자인 아이콘(ic_bottom_bar_community_24)을 쓴다.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SvgPicture &&
            w.bytesLoader is SvgAssetLoader &&
            (w.bytesLoader as SvgAssetLoader).assetName ==
                'assets/icons/nav/icn_community.svg',
      ),
      findsOneWidget,
    );
  });
}
