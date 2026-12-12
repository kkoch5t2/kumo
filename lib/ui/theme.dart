import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Kumo palette: sky field, white cards, tangerine for streak and XP, mint for right, coral for wrong.
class K {
  static const sky = Color(0xFF2F7BFF);
  static const skyDark = Color(0xFF1D5AD0);
  static const sun = Color(0xFFFF9F1C);
  static const sunDark = Color(0xFFD97E00);
  static const ok = Color(0xFF12B886);
  static const okDark = Color(0xFF0B8A63);
  static const bad = Color(0xFFF03E5A);
  static const badDark = Color(0xFFC12740);
  static const ink = Color(0xFF13203A);

  static bool dark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color bg(BuildContext c) => dark(c) ? const Color(0xFF0A1222) : const Color(0xFFEEF4FF);
  static Color card(BuildContext c) => dark(c) ? const Color(0xFF131D33) : Colors.white;
  static Color text(BuildContext c) => dark(c) ? const Color(0xFFEAF0FF) : ink;
  static Color mute(BuildContext c) => dark(c) ? const Color(0xFF9AA8C4) : const Color(0xFF5B6B88);
  static Color line(BuildContext c) => dark(c) ? const Color(0xFF26324A) : const Color(0xFFDBE5F6);
  static Color soft(BuildContext c) => dark(c) ? const Color(0xFF1A2848) : const Color(0xFFE6EFFF);
  static Color band(BuildContext c) => dark(c) ? const Color(0xFF14295A) : sky;
  static Color okSoft(BuildContext c) => dark(c) ? const Color(0xFF0F3A2E) : const Color(0xFFDCF7EC);
  static Color badSoft(BuildContext c) => dark(c) ? const Color(0xFF45161F) : const Color(0xFFFFE3E7);
  static Color midSoft(BuildContext c) => dark(c) ? const Color(0xFF3A2A0C) : const Color(0xFFFFF3DC);

  static const en = TextStyle(fontFamily: 'MPLUSRounded1c', letterSpacing: .1);
}

ThemeData kumoTheme(Brightness b) {
  final base = ThemeData(
    brightness: b,
    colorScheme: ColorScheme.fromSeed(seedColor: K.sky, brightness: b),
    useMaterial3: true,
    fontFamily: 'MPLUSRounded1c',
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    scaffoldBackgroundColor: b == Brightness.dark ? const Color(0xFF0A1222) : const Color(0xFFEEF4FF),
    textTheme: base.textTheme.apply(fontFamily: 'MPLUSRounded1c'),
  );
}

/// The signature chunky 3D button: sits on a darker ledge and sinks when pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({super.key, required this.label, this.onTap, this.color = K.sky, this.shadow = K.skyDark, this.fg = Colors.white, this.height = 56, this.icon, this.expand = true});
  final String label;
  final VoidCallback? onTap;
  final Color color, shadow, fg;
  final double height;
  final Widget? icon;
  final bool expand;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final face = enabled ? widget.color : K.line(context);
    final ledge = enabled ? widget.shadow : Color.lerp(K.line(context), Colors.black, .12)!;
    final fg = enabled ? widget.fg : K.mute(context);
    const depth = 5.0;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            IconTheme(
              data: IconThemeData(color: fg),
              child: widget.icon!,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? widget.onTap : null,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: SizedBox(
          height: widget.height + depth,
          width: widget.expand ? double.infinity : null,
          child: Stack(
            children: [
              // Without expand, an invisible copy of the label gives the
              // button its width; a Stack of only positioned children would
              // otherwise take all the width it is offered (Issue #21).
              if (!widget.expand)
                Visibility.maintain(
                  visible: false,
                  child: SizedBox(
                    height: widget.height + depth,
                    child: Center(child: content),
                  ),
                ),
              Positioned.fill(
                top: depth,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: ledge, borderRadius: BorderRadius.circular(16)),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                left: 0,
                right: 0,
                top: _down ? depth - 1 : 0,
                height: widget.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: face, borderRadius: BorderRadius.circular(16)),
                  child: Center(child: content),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White rounded card with a soft border.
class KCard extends StatelessWidget {
  const KCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: K.card(context),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: K.line(context), width: 2),
    ),
    child: child,
  );
}

/// Rounded progress bar that animates to its value.
class Meter extends StatelessWidget {
  const Meter({super.key, required this.value, this.color = K.sky, this.height = 12, this.marker});
  final double value;
  final Color color;
  final double height;
  final double? marker;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      return SizedBox(
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(color: K.soft(context), borderRadius: BorderRadius.circular(99)),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0, 1)),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Container(
                width: c.maxWidth * v,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
              ),
            ),
            if (marker != null)
              Positioned(
                left: c.maxWidth * marker!.clamp(0, 1) - 1.5,
                top: -2,
                bottom: -2,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(color: K.sun, borderRadius: BorderRadius.circular(2)),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// Fades and slides a child up once, [delay] ms after it first appears.
class Rise extends StatelessWidget {
  const Rise({super.key, required this.delay, required this.child});
  final int delay;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay),
      curve: Interval(delay / (520 + delay), 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 28), child: c),
      ),
      child: child,
    );
  }
}

/// A slow "breathing" scale that invites a tap.
class Breath extends StatefulWidget {
  const Breath({super.key, required this.child, this.on = true});
  final Widget child;
  final bool on;
  @override
  State<Breath> createState() => _BreathState();
}

class _BreathState extends State<Breath> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.on || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) return widget.child;
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.035).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// Brand blue that stays readable on the dark background.
Color accent(BuildContext c) => K.dark(c) ? const Color(0xFF8DB4FF) : K.sky;

/// Bold heading above a group of cards.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: K.text(context)),
        ),
      ),
      ?trailing,
    ],
  );
}

/// Large page title at the top of a tab.
class TabHeader extends StatelessWidget {
  const TabHeader(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: K.text(context), letterSpacing: -.3, height: 1.2),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: K.mute(context)),
          ),
        ],
      ],
    ),
  );
}

/// A tappable card that sits on a thicker bottom edge and presses down, like [ChunkyButton].
class PressCard extends StatefulWidget {
  const PressCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14), this.semantics});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final String? semantics;
  @override
  State<PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<PressCard> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final line = K.line(context);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: widget.onTap == null
            ? null
            : (_) {
                setState(() => down = false);
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          margin: EdgeInsets.only(top: down ? 3 : 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: K.card(context),
            borderRadius: BorderRadius.circular(20),
            border: Border(
              left: BorderSide(color: line, width: 2),
              right: BorderSide(color: line, width: 2),
              top: BorderSide(color: line, width: 2),
              bottom: BorderSide(color: line, width: down ? 2 : 5),
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
