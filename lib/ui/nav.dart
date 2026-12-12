import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The tabs of the bottom bar, in order.
enum KumoTab {
  home('ホーム', Icons.home_rounded),
  practice('練習', Icons.school_rounded),
  review('復習', Icons.history_rounded),
  stats('記録', Icons.insights_rounded),
  settings('設定', Icons.settings_rounded);

  const KumoTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Bottom bar: the active tab sits in a raised pill, like a pressed key.
class KumoNavBar extends StatelessWidget {
  const KumoNavBar({super.key, required this.current, required this.onTap, this.reviewBadge = 0});
  final KumoTab current;
  final ValueChanged<KumoTab> onTap;
  final int reviewBadge;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: K.card(context),
      border: Border(top: BorderSide(color: K.line(context), width: 2)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 70,
        child: Row(
          children: [
            for (final t in KumoTab.values)
              Expanded(
                child: _NavItem(tab: t, on: t == current, badge: t == KumoTab.review ? reviewBadge : 0, onTap: () => onTap(t)),
              ),
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.on, required this.badge, required this.onTap});
  final KumoTab tab;
  final bool on;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = accent(context);
    // Selected: a solid blue key with a white icon, sitting on a darker ledge.
    final face = K.dark(context) ? const Color(0xFF3D86FF) : K.sky;
    final ledge = K.dark(context) ? const Color(0xFF1B4DB0) : K.skyDark;
    final color = on ? a : K.mute(context);
    return Semantics(
      button: true,
      selected: on,
      label: badge > 0 ? '${tab.label}、$badge件' : tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  width: on ? 60 : 46,
                  height: 36,
                  decoration: BoxDecoration(
                    color: on ? face : Colors.transparent,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: on ? [BoxShadow(color: ledge, offset: const Offset(0, 3))] : null,
                  ),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    scale: on ? 1.1 : 1,
                    child: Icon(tab.icon, size: 25, color: on ? Colors.white : K.mute(context)),
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    right: on ? -6 : 0,
                    top: -5,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: K.sun,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: K.card(context), width: 2),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, height: 1.25),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              tab.label,
              style: TextStyle(fontSize: 12, fontWeight: on ? FontWeight.w900 : FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
