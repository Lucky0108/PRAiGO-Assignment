import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../models/hangout_draft.dart';
import '../models/idea.dart';
import '../models/vibe.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/home_tabs.dart';
import '../state/ideas_notifier.dart';
import '../state/providers.dart';
import '../widgets/backdrop.dart';
import '../widgets/hangout_actions.dart';
import '../widgets/look.dart';
import '../widgets/people_stepper.dart';
import '../widgets/poster.dart';
import '../widgets/seats.dart';
import '../widgets/time_label.dart';

/// The form for starting a hangout, changing one, or doing one again.
///
/// What is being typed is kept here and not in Riverpod, because no other
/// screen needs it and it should disappear when the form closes.
class HangoutFormScreen extends ConsumerStatefulWidget {
  const HangoutFormScreen({super.key, this.editing, this.repeating, this.idea});

  /// The hangout being changed.
  final Hangout? editing;

  /// A past hangout to copy everything from except the time.
  final Hangout? repeating;

  /// The idea that is becoming a plan. It leaves the board once this is posted.
  final Idea? idea;

  @override
  ConsumerState<HangoutFormScreen> createState() => _HangoutFormScreenState();
}

class _HangoutFormScreenState extends ConsumerState<HangoutFormScreen> {
  static const _quickMinutes = [15, 30, 60, 120];

  late final _source = widget.editing ?? widget.repeating;
  late final _title = TextEditingController(
    text: _source?.title ?? widget.idea?.title,
  );
  late final _place = TextEditingController(text: _source?.place);
  late final _findUs = TextEditingController(text: _source?.findUs);
  late DateTime _startsAt = widget.editing?.startsAt ?? _inMinutes(30);

  /// The time shortcut in use, or null for a time picked by hand.
  late int? _quickChoice = widget.editing == null ? 30 : null;
  late int _maxPeople = _source?.maxPeople ?? _sizeFor(widget.idea);

  late Vibe? _chosenVibe = _source?.chosenVibe;

  // Compared with the draft to tell whether anything would be lost.
  late final _untouched = _summary(_draft);

  // Errors stay hidden until the first try, so an untouched form isn't red.
  bool _showErrors = false;
  bool _posting = false;

  /// Room for everyone who was interested.
  static int _sizeFor(Idea? idea) => idea == null
      ? 4
      : max(
          idea.needed,
          idea.interested.length,
        ).clamp(minPeople, maxPeopleLimit);

  DateTime get _now => ref.read(clockProvider)();

  HangoutDraft get _draft => HangoutDraft(
    title: _title.text,
    place: _place.text,
    findUs: _findUs.text,
    startsAt: _startsAt,
    maxPeople: _maxPeople,
    chosenVibe: _chosenVibe,
    alreadyGoing: _going.length,
  );

  /// Who is in now, read fresh because people can join while the form is open.
  List<Student> get _going {
    final me = ref.read(currentStudentProvider);
    final editing = widget.editing;
    if (editing == null) return [me];
    final all = ref.read(hangoutsProvider).value ?? const <Hangout>[];
    return all
        .firstWhere((h) => h.id == editing.id, orElse: () => editing)
        .going;
  }

  String _summary(HangoutDraft draft) => [
    draft.title,
    draft.place,
    draft.findUs,
    draft.startsAt,
    draft.maxPeople,
    draft.chosenVibe,
  ].join('|');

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
    final notifier = ref.read(hangoutsProvider.notifier);
    final editing = widget.editing;
    var done = true;
    if (editing == null) {
      await notifier.create(draft);
      final idea = widget.idea;
      if (idea != null) await ref.read(ideasProvider.notifier).remove(idea.id);
      // Shows the new plan, wherever the form was opened from.
      ref.read(discoverSideProvider.notifier).pick(DiscoverSide.plans);
      if (ref.read(homeTabProvider) == HomeTab.profile) {
        ref.read(homeTabProvider.notifier).pick(HomeTab.discover);
      }
    } else {
      done = await notifier.edit(editing.id, draft);
    }
    if (!mounted) return;
    if (!done) {
      say(ScaffoldMessenger.of(context), "It has started, so it can't change");
    }
    Navigator.pop(context);
  }

  Future<void> _leaveForm() async {
    final discard = await ask(
      context,
      title: widget.editing == null ? 'Discard this plan?' : 'Undo changes?',
      message: "What you've typed will be lost.",
      yes: 'Discard',
      no: 'Keep editing',
    );
    if (discard && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    _untouched; // Remember the starting point before anything is typed.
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
    final now = ref.watch(nowProvider);
    final startError = draft.startError(now);
    // Someone joining can raise the smallest size allowed.
    ref.watch(hangoutsProvider);
    final clash = clashWith(
      draft.startsAt,
      ref.watch(plansProvider),
      ignoreId: widget.editing?.id,
    );
    final changed = _summary(draft) != _untouched;

    return PopScope(
      canPop: !changed || _posting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveForm();
      },
      child: Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: const BackButton(),
            title: Text(widget.editing == null ? 'Start a plan' : 'Edit plan'),
          ),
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
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final vibe in Vibe.values)
                              ChoiceChip(
                                label: Text(vibe.label),
                                selected: draft.vibe == vibe,
                                onSelected: (_) =>
                                    setState(() => _chosenVibe = vibe),
                              ),
                          ],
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
                            for (final place in ref.watch(
                              popularPlacesProvider,
                            ))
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
                          'Starts at ${clockLabel(context, _startsAt, now)}',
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
                        if (clash != null && startError == null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Close to ${clash.title}, which you have at '
                              '${clockLabel(context, clash.startsAt, now)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        const SizedBox(height: 24),
                        PeopleStepper(
                          label: 'Up to $_maxPeople people, including you',
                          value: _maxPeople,
                          min: draft.fewestPeople,
                          max: maxPeopleLimit,
                          onChanged: (people) =>
                              setState(() => _maxPeople = people),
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
                      child: Text(
                        widget.editing == null ? 'Post plan' : 'Save changes',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
      vibe: draft.vibe,
      when: startLabel(draft.startsAt, ref.watch(nowProvider)),
      clockTime: clockLabel(context, draft.startsAt, ref.watch(nowProvider)),
      where: [
        place.isEmpty ? 'Somewhere on campus' : place,
        if (findUs.isNotEmpty) findUs,
      ].join(' · '),
      footer: Seats(going: _going, maxPeople: draft.maxPeople, me: me),
    );
  }
}
