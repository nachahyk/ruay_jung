import 'package:flutter/material.dart';

/// Ruay Jung's palette, after the "Expense Tracker" UI kit: a coral accent,
/// slate header bands, a soft grey ground with white cards, the kit's
/// green for money left, and its pastel category colors (in `rj_ui.dart`).
/// The kit's own coral and green are deepened a little so text on them
/// stays legible; [dark] is derived in the same spirit (the kit has none).
///
/// Token names predate this palette (e.g. [gold] is now the coral accent) —
/// kept so every screen picks up the new colors unchanged. A [ThemeExtension]
/// so widgets repaint on a light/dark switch — look it up via [AppColors.of].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.cover,
    required this.coverDeep,
    required this.page,
    required this.pageLine,
    required this.pageCard,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.onCover,
    required this.onCoverMuted,
    required this.gold,
    required this.goldBright,
    required this.goldTint,
    required this.emerald,
    required this.emeraldTint,
    required this.clay,
    required this.clayTint,
    required this.background,
    required this.card,
    required this.hero,
    required this.heroDeep,
    required this.onHero,
    required this.onHeroMuted,
    required this.onAccent,
  });

  /// Bar/app-bar ground behind non-hero screens.
  final Color cover;
  final Color coverDeep;
  final Color page;
  /// Hairlines and dividers, and progress-bar tracks.
  final Color pageLine;
  final Color pageCard;
  /// Text on a card.
  final Color ink;
  final Color inkMuted;
  /// Decorative only (inactive bars, faint labels) — not for body text.
  final Color inkFaint;
  /// Text on the page ground (section titles).
  final Color onCover;
  final Color onCoverMuted;
  /// The coral accent (kept under its original token name): primary buttons, the selected tab, today's bar.
  final Color gold;
  /// Accent-colored *text* on light surfaces (links, "See all") — deeper than [gold] so it stays legible.
  final Color goldBright;
  /// A soft wash of the accent behind accent-colored icons.
  final Color goldTint;
  /// Income / money left — the kit's green, deepened for legible text.
  final Color emerald;
  final Color emeraldTint;
  /// Expense / over budget.
  final Color clay;
  final Color clayTint;
  /// Page ground behind the cards.
  final Color background;
  /// Card surface.
  final Color card;
  /// The slate header band every tab opens with (a top→bottom gradient from [hero] to [heroDeep]), and the text on it.
  final Color hero;
  final Color heroDeep;
  final Color onHero;
  final Color onHeroMuted;
  /// Text/icons on an accent or status fill (coral, green, red): white on light, dark ink on dark, where the fills are brighter.
  final Color onAccent;

  /// Grey ground, white cards, slate headers, coral accent.
  static const light = AppColors(
    cover: Color(0xFFF2F2F4),
    coverDeep: Color(0xFFFFFFFF),
    page: Color(0xFFFFFFFF),
    pageLine: Color(0xFFE6E6EB),
    pageCard: Color(0xFFFFFFFF),
    ink: Color(0xFF2D2F36),
    inkMuted: Color(0xFF666975),
    inkFaint: Color(0xFF9EA1AB),
    onCover: Color(0xFF2D2F36),
    onCoverMuted: Color(0xFF666975),
    gold: Color(0xFFE8642F),
    goldBright: Color(0xFFB54A1C),
    goldTint: Color(0xFFFFE9DF),
    emerald: Color(0xFF1B8F4C),
    emeraldTint: Color(0xFFDDF3E6),
    clay: Color(0xFFD2453C),
    clayTint: Color(0xFFFBE2DF),
    background: Color(0xFFF2F2F4),
    card: Color(0xFFFFFFFF),
    hero: Color(0xFF5B616C),
    heroDeep: Color(0xFF474C56),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFCDD0D7),
    onAccent: Color(0xFFFFFFFF),
  );

  /// Charcoal ground and cards, slate headers, a brighter coral with dark text on fills.
  static const dark = AppColors(
    cover: Color(0xFF1C1D22),
    coverDeep: Color(0xFF22242A),
    page: Color(0xFF272930),
    pageLine: Color(0xFF383B43),
    pageCard: Color(0xFF2E3038),
    ink: Color(0xFFECEDF1),
    inkMuted: Color(0xFFA3A6B0),
    inkFaint: Color(0xFF747884),
    onCover: Color(0xFFECEDF1),
    onCoverMuted: Color(0xFFA3A6B0),
    gold: Color(0xFFFF8A5B),
    goldBright: Color(0xFFFF9A70),
    goldTint: Color(0xFF45302A),
    emerald: Color(0xFF34C46E),
    emeraldTint: Color(0xFF1E3A2A),
    clay: Color(0xFFFF6B61),
    clayTint: Color(0xFF45292A),
    background: Color(0xFF1C1D22),
    card: Color(0xFF272930),
    hero: Color(0xFF3B3F48),
    heroDeep: Color(0xFF2C2F36),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFB9BCC5),
    onAccent: Color(0xFF1C1D22),
  );

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? cover,
    Color? coverDeep,
    Color? page,
    Color? pageLine,
    Color? pageCard,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? onCover,
    Color? onCoverMuted,
    Color? gold,
    Color? goldBright,
    Color? goldTint,
    Color? emerald,
    Color? emeraldTint,
    Color? clay,
    Color? clayTint,
    Color? background,
    Color? card,
    Color? hero,
    Color? heroDeep,
    Color? onHero,
    Color? onHeroMuted,
    Color? onAccent,
  }) {
    return AppColors(
      cover: cover ?? this.cover,
      coverDeep: coverDeep ?? this.coverDeep,
      page: page ?? this.page,
      pageLine: pageLine ?? this.pageLine,
      pageCard: pageCard ?? this.pageCard,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      onCover: onCover ?? this.onCover,
      onCoverMuted: onCoverMuted ?? this.onCoverMuted,
      gold: gold ?? this.gold,
      goldBright: goldBright ?? this.goldBright,
      goldTint: goldTint ?? this.goldTint,
      emerald: emerald ?? this.emerald,
      emeraldTint: emeraldTint ?? this.emeraldTint,
      clay: clay ?? this.clay,
      clayTint: clayTint ?? this.clayTint,
      background: background ?? this.background,
      card: card ?? this.card,
      hero: hero ?? this.hero,
      heroDeep: heroDeep ?? this.heroDeep,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      cover: Color.lerp(cover, other.cover, t)!,
      coverDeep: Color.lerp(coverDeep, other.coverDeep, t)!,
      page: Color.lerp(page, other.page, t)!,
      pageLine: Color.lerp(pageLine, other.pageLine, t)!,
      pageCard: Color.lerp(pageCard, other.pageCard, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      onCover: Color.lerp(onCover, other.onCover, t)!,
      onCoverMuted: Color.lerp(onCoverMuted, other.onCoverMuted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldBright: Color.lerp(goldBright, other.goldBright, t)!,
      goldTint: Color.lerp(goldTint, other.goldTint, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldTint: Color.lerp(emeraldTint, other.emeraldTint, t)!,
      clay: Color.lerp(clay, other.clay, t)!,
      clayTint: Color.lerp(clayTint, other.clayTint, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroDeep: Color.lerp(heroDeep, other.heroDeep, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
