import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';
import 'look.dart';

/// The card for a plan: what it is on a bright top, the details on paper.
///
/// The feed uses it for each hangout, and the form uses it to preview the one
/// being written. Its colour comes from the kind of plan.
class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.title,
    required this.vibe,
    required this.when,
    required this.clockTime,
    required this.where,
    this.footer,
    this.faded = false,
    this.onTap,
  });

  final String title;

  /// The kind of plan, which decides the colour.
  final Vibe vibe;

  /// Such as "in 20 min".
  final String when;
  final String clockTime;
  final String where;
  final Widget? footer;

  /// Full hangouts are duller, so the ones you can join stand out.
  final bool faded;
  final VoidCallback? onTap;

  static const _corner = Radius.circular(26);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = faded ? Color.lerp(vibe.color, line, 0.7)! : vibe.color;
    final onColor = faded ? cream : vibe.onColor;

    return Material(
      color: color,
      borderRadius: const BorderRadius.all(_corner),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomPaint(
              painter: _Hills(onColor.withValues(alpha: 0.12)),
              child: Stack(
                // The paper below covers whatever hangs over the edge.
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -14,
                    bottom: -26,
                    child: Icon(
                      pictureFor(title, vibe),
                      size: 128,
                      color: onColor.withValues(alpha: 0.2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _Pill(when, color: ink, textColor: cream),
                            _Pill(
                              vibe.label,
                              color: onColor.withValues(alpha: 0.14),
                              textColor: onColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.only(right: 40),
                          child: Text(
                            title,
                            style: text.headlineSmall?.copyWith(color: onColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: const BoxDecoration(
                color: paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Fact(Icons.schedule_rounded, clockTime, strong: true),
                  const SizedBox(height: 6),
                  _Fact(Icons.place_outlined, where),
                  if (footer != null) ...[const SizedBox(height: 16), footer!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, {required this.color, required this.textColor});

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: textColor, fontWeight: FontWeight.w700),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, {this.strong = false});

  final IconData icon;
  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(icon, size: 18, color: softInk),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: strong ? ink : softInk,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    ],
  );
}

/// Two soft hills along the bottom of the coloured part.
class _Hills extends CustomPainter {
  const _Hills(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()..color = color;
    final (w, h) = (size.width, size.height);
    canvas
      // Runs on under the paper's rounded corners.
      ..clipRect(Rect.fromLTWH(0, 0, w, h + 22))
      ..drawOval(Rect.fromLTWH(-w * 0.35, h * 0.62, w * 1.05, h * 1.1), brush)
      ..drawOval(Rect.fromLTWH(w * 0.22, h * 0.5, w * 1.1, h * 1.4), brush);
  }

  @override
  bool shouldRepaint(_Hills oldDelegate) => oldDelegate.color != color;
}
