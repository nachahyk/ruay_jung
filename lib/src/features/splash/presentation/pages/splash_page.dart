import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:core_jung/core_jung.dart';

import 'package:ruay_jung/src/theme/app_colors.dart';
import 'package:ruay_jung/src/routes/app_routes.dart';

/// Ruay Jung's launch screen — its logo and name — shown briefly when the app
/// is opened from the switcher, then on to the overview page.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(AppDurations.splash, () {
      if (mounted) context.go(AppRoutes.overview);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    // Ruay Jung's slate header band, with its coral accent on the bar.
    return MiniAppSplash(
      logo: const AssetImage('assets/logo.png', package: 'ruay_jung'),
      title: 'Ruay Jung',
      background: [colors.hero, colors.heroDeep],
      foreground: colors.onHero,
      accent: colors.gold,
    );
  }
}
