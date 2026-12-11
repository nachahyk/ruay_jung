import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ruay_jung/l10n/app_localizations.dart';
import 'package:ruay_jung/src/theme/app_colors.dart';

/// Ruay Jung's shared building blocks: the two-tone hero page every tab
/// uses, cards, section headers, and the per-category icon + color.

// ── Category look ───────────────────────────────────────────────────────

/// The Expense Tracker kit's pastel category colors — fixed in both themes,
/// shown as an icon on a 16% tint of itself — so a category keeps the same
/// color everywhere: its avatar, its donut slice, its legend dot.
const _categoryHues = [
  Color(0xFF9D7DF2), // lavender
  Color(0xFFFF8F7A), // salmon
  Color(0xFF2EC4D6), // aqua
  Color(0xFFEE7FC2), // pink
  Color(0xFF6C8CF0), // periwinkle
  Color(0xFFF5B43C), // sunflower
];

/// Every color a category can be given in the picker: the kit's six pastels
/// first (the automatic colors), then six more, all distinct from each other.
const categoryPalette = [
  ..._categoryHues,
  Color(0xFF2BB673), // mint
  Color(0xFFE5534B), // poppy
  Color(0xFF8A6A4F), // cocoa
  Color(0xFF14A38B), // jade
  Color(0xFFB36AE2), // orchid
  Color(0xFF64748B), // slate
];

/// '#RRGGBB' for a palette color, as stored on the category.
String colorToHex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// The color for a stored '#RRGGBB' value, or null if it isn't one.
Color? colorFromHex(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

const _incomeHue = Color(0xFF2BB673);

typedef CategoryStyle = ({IconData icon, Color color});

/// Icon + color for a category. The icon is matched by keywords in its
/// (user-typed) name, English or Thai. The color is the one picked for it
/// ([color], '#RRGGBB'), else a stable automatic hue from its id.
CategoryStyle categoryStyle({required String id, required String name, bool isIncome = false, String? color}) {
  final lower = name.toLowerCase();
  bool has(List<String> words) => words.any(lower.contains);

  final icon = switch (lower) {
    _ when has(['salary', 'เงินเดือน', 'wage', 'ค่าจ้าง']) => Icons.payments_outlined,
    _ when has(['bonus', 'โบนัส', 'gift', 'ของขวัญ']) => Icons.redeem_outlined,
    _ when has(['invest', 'ลงทุน', 'dividend', 'ปันผล', 'interest', 'ดอกเบี้ย']) => Icons.trending_up,
    _ when has(['coffee', 'กาแฟ', 'cafe', 'คาเฟ่', 'tea', 'ชา']) => Icons.local_cafe_outlined,
    _ when has(['food', 'อาหาร', 'eat', 'กิน', 'meal', 'ข้าว', 'restaurant', 'ร้านอาหาร']) => Icons.restaurant_outlined,
    _ when has(['grocer', 'ของใช้', 'ซูเปอร์', 'market', 'ตลาด']) => Icons.local_grocery_store_outlined,
    _ when has(['drink', 'เครื่องดื่ม', 'bar', 'beer', 'เบียร์']) => Icons.local_bar_outlined,
    _ when has(['transport', 'travel', 'เดินทาง', 'taxi', 'แท็กซี่', 'bts', 'mrt', 'bus', 'รถ', 'fuel', 'gas', 'น้ำมัน']) =>
      Icons.directions_bus_outlined,
    _ when has(['trip', 'เที่ยว', 'holiday', 'flight', 'เครื่องบิน', 'hotel', 'โรงแรม']) => Icons.flight_takeoff,
    _ when has(['shop', 'ช้อป', 'cloth', 'เสื้อผ้า', 'fashion']) => Icons.shopping_bag_outlined,
    _ when has(['bill', 'บิล', 'electric', 'ค่าไฟ', 'water', 'ค่าน้ำ', 'internet', 'เน็ต', 'phone', 'โทรศัพท์', 'utility']) =>
      Icons.receipt_long_outlined,
    _ when has(['rent', 'ค่าเช่า', 'home', 'house', 'บ้าน', 'คอนโด']) => Icons.home_outlined,
    _ when has(['health', 'สุขภาพ', 'doctor', 'หมอ', 'medic', 'ยา', 'gym', 'ฟิตเนส']) => Icons.favorite_border,
    _ when has(['fun', 'entertain', 'บันเทิง', 'movie', 'หนัง', 'game', 'เกม']) => Icons.movie_outlined,
    _ when has(['educat', 'การศึกษา', 'book', 'หนังสือ', 'course', 'เรียน']) => Icons.school_outlined,
    _ when has(['pet', 'สัตว์เลี้ยง', 'แมว', 'หมา']) => Icons.pets_outlined,
    _ => isIncome ? Icons.savings_outlined : Icons.sell_outlined,
  };
  final picked = colorFromHex(color);
  final hue = picked ?? (isIncome ? _incomeHue : _categoryHues[id.hashCode.abs() % _categoryHues.length]);
  return (icon: icon, color: hue);
}

/// A category's icon on a soft tint of its own color, in a circle.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({super.key, required this.style, this.size = 44});

  final CategoryStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: style.color.withValues(alpha: 0.16), shape: BoxShape.circle),
      child: Icon(style.icon, size: size * 0.46, color: style.color),
    );
  }
}

/// The category color palette as round swatches; the selected one is
/// ringed and ticked.
class CategoryColorPicker extends StatelessWidget {
  const CategoryColorPicker({super.key, required this.selected, required this.onChanged});

  final Color? selected;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final color in categoryPalette)
          Semantics(
            button: true,
            selected: selected?.toARGB32() == color.toARGB32(),
            label: colorToHex(color),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onChanged(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected?.toARGB32() == color.toARGB32() ? colors.ink : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: selected?.toARGB32() == color.toARGB32()
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Surfaces ────────────────────────────────────────────────────────────

/// The standard card: [AppColors.card] with a large radius and a soft,
/// low shadow.
class RjCard extends StatelessWidget {
  const RjCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  static const radius = 24.0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A section title on the page ground, with an optional trailing action.
class RjSectionHeader extends StatelessWidget {
  const RjSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: colors.onCover)),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: colors.goldBright,
                visualDensity: VisualDensity.compact,
                // From the theme's label style, so it keeps the app font.
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// A small rounded label on the hero (e.g. "29 days left").
class RjHeroChip extends StatelessWidget {
  const RjHeroChip({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.onHero.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.onHero),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: colors.onHero)),
        ],
      ),
    );
  }
}

// ── The two-tone page ───────────────────────────────────────────────────

/// Every tab's layout: a slate hero band (back-to-switcher, title, then
/// [hero] — the page's headline figure), an optional [overlap] card that
/// straddles the hero's bottom edge, then [children] on the page ground.
///
/// Leaves room at the bottom for the floating nav bar, and supports
/// pull-to-refresh via [onRefresh].
class RjHeroPage extends StatelessWidget {
  const RjHeroPage({
    super.key,
    required this.title,
    this.hero,
    this.overlap,
    this.children = const [],
    this.onRefresh,
    this.floatingActionButton,
  });

  final String title;
  final Widget? hero;
  final Widget? overlap;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final Widget? floatingActionButton;

  /// How far [overlap] hangs below the hero's bottom edge.
  static const _overlapDepth = 56.0;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final topInset = MediaQuery.paddingOf(context).top;

    final heroSection = Stack(
      children: [
        Positioned.fill(
          bottom: overlap == null ? 0 : _overlapDepth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.hero, colors.heroDeep],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, topInset + 8, 20, overlap == null ? 28 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    color: colors.onHero,
                    tooltip: l10n.navBackToSwitcher,
                    onPressed: () => context.go('/'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: colors.onHero),
                    ),
                  ),
                ],
              ),
              if (hero != null) ...[
                const SizedBox(height: 14),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: hero),
              ],
              if (overlap != null) ...[
                const SizedBox(height: 22),
                overlap!,
              ],
            ],
          ),
        ),
      ],
    );

    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      // Room at the bottom for the floating nav bar (and a FAB above it).
      padding: const EdgeInsets.only(bottom: 128),
      children: [
        heroSection,
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: colors.background,
      // Lifted clear of the floating nav bar the page scrolls under.
      floatingActionButton: floatingActionButton == null
          ? null
          : Padding(padding: const EdgeInsets.only(bottom: 84), child: floatingActionButton),
      body: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list),
      ),
    );
  }
}
