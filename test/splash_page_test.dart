import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:core_jung/core_jung.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';

import 'package:ruay_jung/src/features/splash/presentation/pages/splash_page.dart';

void main() {
  testWidgets('shows the Ruay Jung logo, then moves on to the app', (tester) async {
    final router = GoRouter(
      initialLocation: '/ruay-jung',
      routes: [
        GoRoute(path: '/ruay-jung', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/ruay-jung/overview', builder: (_, _) => const Text('landed')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(
      theme: ThemeData(extensions: const [AppColors.light]),
      routerConfig: router,
    ));
    await tester.pump();

    final splash = tester.widget<MiniAppSplash>(find.byType(MiniAppSplash));
    expect(splash.title, 'Ruay Jung');
    expect((splash.logo as AssetImage).keyName, 'packages/ruay_jung/assets/logo.png');
    expect(find.text('landed'), findsNothing);
    expect(splash.background, [AppColors.light.hero, AppColors.light.heroDeep], reason: 'painted in the app\'s brand colors');

    await tester.pump(AppDurations.splash);
    await tester.pumpAndSettle();
    expect(find.text('landed'), findsOneWidget);
  });
}
