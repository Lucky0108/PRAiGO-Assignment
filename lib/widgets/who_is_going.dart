import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../models/vibe.dart';
import 'hangout_card.dart';
import 'look.dart';
import 'seats.dart';

/// Shows everyone who is going, since who will be there often decides it.
void showWhoIsGoing(BuildContext context, Hangout hangout, Student me) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hangout.title, style: text.headlineSmall),
            const SizedBox(height: 4),
            Text(placeLine(hangout), style: text.bodyMedium),
            const SizedBox(height: 24),
            Text("Who's going", style: text.titleMedium),
            const SizedBox(height: 4),
            for (final student in hangout.going)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: vibeOf(hangout.title).color,
                  child: Face(student, isMe: student == me),
                ),
                title: Text(student.name),
                trailing: student == hangout.host ? const Text('Host') : null,
              ),
          ],
        ),
      );
    },
  );
}
