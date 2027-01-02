import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import 'hangout_actions.dart';
import 'look.dart';

/// A hangout on one line, for lists where a whole poster would be too much.
class PlanRow extends StatelessWidget {
  const PlanRow(
    this.hangout, {
    super.key,
    required this.title,
    required this.lines,
    this.color,
    this.trailing,
  });

  final Hangout hangout;
  final String title;
  final List<String> lines;

  /// The text colour, when the row sits on a dark panel.
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final main = color ?? Theme.of(context).colorScheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => openDetails(context, hangout),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: hangout.vibe.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                pictureFor(hangout.title, hangout.vibe),
                color: ink,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium?.copyWith(color: main)),
                  for (final line in lines)
                    Text(
                      line,
                      style: text.bodyMedium?.copyWith(
                        color: main.withValues(alpha: 0.78),
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
