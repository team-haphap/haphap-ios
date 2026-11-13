import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    expect(find.byIcon(Icons.forum_outlined), findsOneWidget);
  });
}
