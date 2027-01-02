import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout_draft.dart';
import '../models/idea.dart';
import '../state/ideas_notifier.dart';
import 'look.dart';
import 'people_stepper.dart';

/// Asks for an idea and puts it on the board.
Future<void> popAnIdea(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const _PopIdeaSheet(),
);

class _PopIdeaSheet extends ConsumerStatefulWidget {
  const _PopIdeaSheet();

  @override
  ConsumerState<_PopIdeaSheet> createState() => _PopIdeaSheetState();
}

class _PopIdeaSheetState extends ConsumerState<_PopIdeaSheet> {
  final _title = TextEditingController();
  int _needed = 4;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _pop() {
    setState(() => _error = Idea.titleError(_title.text));
    if (_error != null) return;
    ref.read(ideasProvider.notifier).pop(_title.text, needed: _needed);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pop an idea', style: text.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'No time or place needed yet. Nobody sees who it came from.',
            style: text.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _title,
            autofocus: true,
            maxLength: maxTitleLength,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _pop(),
            decoration: InputDecoration(
              hintText: 'Picnic, everyone brings one dish',
              counterText: '',
              fillColor: night,
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          PeopleStepper(
            label: 'Make it a plan at $_needed people',
            value: _needed,
            min: minPeople,
            max: maxPeopleLimit,
            onChanged: (needed) => setState(() => _needed = needed),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            onPressed: _pop,
            child: const Text('Pop it'),
          ),
        ],
      ),
    );
  }
}
