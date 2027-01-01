import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';
import 'look.dart';

/// A bright card that looks like a poster on a campus notice board.
///
/// The feed uses it for each hangout, and the create form uses it to preview
/// the one being written. Its colour and picture come from the title.
class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.title,
    required this.when,
    required this.clockTime,
    required this.where,
    required this.footer,
    this.pictureFrom,
    this.faded = false,
    this.onTap,
  });

  final String title;

  /// Such as "in 20 min".
  final String when;
  final String clockTime;
  final String where;
  final Widget footer;

  /// The text to choose the colour and picture from, if not [title].
  final String? pictureFrom;

  /// Full hangouts are paler, so the ones you can join stand out.
  final bool faded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final source = pictureFrom ?? title;
    final bright = vibeOf(source).color;
    final color = faded
        ? Color.lerp(bright, const Color(0xFFE4E1EC), 0.65)!
        : bright;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -22,
                top: -18,
                child: Transform.rotate(
                  angle: 0.2,
                  child: Icon(
                    pictureFor(source),
                    size: 148,
                    color: Colors.white.withValues(alpha: 0.38),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: ink,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            when,
                            style: text.labelLarge?.copyWith(color: bright),
                          ),
                        ),
                        Text(
                          clockTime,
                          style: text.labelLarge?.copyWith(color: ink),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.only(right: 56),
                      child: Text(
                        title,
                        style: text.headlineSmall?.copyWith(color: ink),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      where,
                      style: text.bodyMedium?.copyWith(
                        color: ink.withValues(alpha: 0.82),
                      ),
                    ),
                    const SizedBox(height: 18),
                    footer,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
