import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout_draft.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import '../widgets/poster.dart';
import '../widgets/seats.dart';
import '../widgets/time_label.dart';

/// The form for starting a hangout.
///
/// What is being typed is kept here and not in Riverpod, because no other
/// screen needs it and it should disappear when the form closes.
class CreateHangoutScreen extends ConsumerStatefulWidget {
  const CreateHangoutScreen({super.key});

  @override
  ConsumerState<CreateHangoutScreen> createState() =>
      _CreateHangoutScreenState();
}

class _CreateHangoutScreenState extends ConsumerState<CreateHangoutScreen> {
  static const _quickMinutes = [15, 30, 60, 120];

  final _title = TextEditingController();
  final _place = TextEditingController();
  final _findUs = TextEditingController();
  late DateTime _startsAt = _inMinutes(30);
  int? _quickChoice = 30;
  int _maxPeople = 4;

  // Errors stay hidden until the first try, so an untouched form isn't red.
  bool _showErrors = false;
  bool _posting = false;

  DateTime get _now => ref.read(clockProvider)();

  HangoutDraft get _draft => HangoutDraft(
    title: _title.text,
    place: _place.text,
    findUs: _findUs.text,
    startsAt: _startsAt,
    maxPeople: _maxPeople,
  );

  /// Rounded up to the next 5 minutes, since people say 4:15 and not 4:13.
  DateTime _inMinutes(int minutes) {
    final time = _now.add(Duration(minutes: minutes));
    return DateTime(
      time.year,
      time.month,
      time.day,
      time.hour,
      (time.minute / 5).ceil() * 5,
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _quickChoice = null;
      _startsAt = nextTimeAt(picked.hour, picked.minute, _now);
    });
  }

  Future<void> _post() async {
    final draft = _draft;
    if (!draft.isValid(_now)) {
      ref.read(nowProvider.notifier).refresh();
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _posting = true);
    // Otherwise a filter could hide the hangout that is being posted.
    ref.read(feedFilterProvider.notifier).show(null);
    await ref.read(hangoutsProvider.notifier).create(draft);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _findUs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = _draft;
    final startError = draft.startError(ref.watch(nowProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Start a hangout')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _preview(draft),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _title,
                      onChanged: (_) => setState(() {}),
                      maxLength: maxTitleLength,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: "What's the plan?",
                        hintText: 'Chai and a break',
                        counterText: '',
                        errorText: _showErrors ? draft.titleError : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _place,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Where?',
                        errorText: _showErrors ? draft.placeError : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Popular this week',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final place in ref.watch(popularPlacesProvider))
                          ActionChip(
                            label: Text(place),
                            onPressed: () =>
                                setState(() => _place.text = place),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _findUs,
                      onChanged: (_) => setState(() {}),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'How will they find you? (optional)',
                        hintText: 'Table by the window',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Starts at ${TimeOfDay.fromDateTime(_startsAt).format(context)}',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final minutes in _quickMinutes)
                          ChoiceChip(
                            label: Text(
                              minutes < 60
                                  ? '$minutes min'
                                  : '${minutes ~/ 60} h',
                            ),
                            selected: _quickChoice == minutes,
                            onSelected: (_) => setState(() {
                              _quickChoice = minutes;
                              _startsAt = _inMinutes(minutes);
                            }),
                          ),
                        ChoiceChip(
                          label: const Text('Pick a time'),
                          selected: _quickChoice == null,
                          onSelected: (_) => _pickTime(),
                        ),
                      ],
                    ),
                    if (startError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          startError,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Up to $_maxPeople people, including you',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        IconButton.outlined(
                          tooltip: 'Fewer people',
                          onPressed: _maxPeople > minPeople
                              ? () => setState(() => _maxPeople--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: 'More people',
                          onPressed: _maxPeople < maxPeopleLimit
                              ? () => setState(() => _maxPeople++)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Outside the scrolling part, so it stays above the keyboard.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _posting ? null : _post,
                  child: const Text('Post hangout'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The card other students will see, updated on every keystroke.
  Widget _preview(HangoutDraft draft) {
    final me = ref.watch(currentStudentProvider);
    final title = draft.title.trim();
    final place = draft.place.trim();
    final findUs = draft.findUs.trim();
    return Poster(
      title: title.isEmpty ? 'Your plan' : title,
      pictureFrom: title,
      when: startLabel(draft.startsAt, ref.watch(nowProvider)),
      clockTime: TimeOfDay.fromDateTime(draft.startsAt).format(context),
      where: [
        place.isEmpty ? 'Somewhere on campus' : place,
        if (findUs.isNotEmpty) findUs,
      ].join(' · '),
      footer: Seats(going: [me], maxPeople: draft.maxPeople, me: me),
    );
  }
}
