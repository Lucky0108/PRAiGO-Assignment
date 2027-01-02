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
    this.trailing,
  });

  final Hangout hangout;
  final String title;
  final List<String> lines;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
                color: hangout.vibe.onColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  for (final line in lines)
                    Text(line, style: text.bodyMedium?.copyWith(color: muted)),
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
