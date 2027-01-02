import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/universities.dart';
import '../models/profile.dart';
import '../state/feed.dart';
import '../state/profile_notifier.dart';
import '../state/providers.dart';
import '../widgets/hangout_actions.dart';
import '../widgets/look.dart';

/// Where you say who you are, so people know who is turning up.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return profile.hasValue
        ? _ProfileForm(profile.requireValue)
        : const Center(child: CircularProgressIndicator());
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm(this.saved);

  final Profile saved;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _name = TextEditingController(text: widget.saved.name);
  late final _age = TextEditingController(
    text: widget.saved.age?.toString() ?? '',
  );
  late final _university = TextEditingController(text: widget.saved.university);
  final _universityFocus = FocusNode();
  late final _course = TextEditingController(text: widget.saved.course);
  late final _about = TextEditingController(text: widget.saved.about);
  late String? _gender = widget.saved.gender;
  late String? _year = widget.saved.year;
  bool _showErrors = false;

  /// True from a save until the next change, so the button can say so.
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    for (final field in [_name, _age, _university, _course, _about]) {
      field.addListener(_changed);
    }
  }

  void _changed() {
    if (_saved) setState(() => _saved = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _university.dispose();
    _universityFocus.dispose();
    _course.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final problem =
        Profile.nameError(_name.text) ?? Profile.ageError(_age.text);
    setState(() => _showErrors = problem != null);
    final messenger = ScaffoldMessenger.of(context);
    if (problem != null) {
      // The field itself may be scrolled out of sight.
      say(messenger, problem);
      return;
    }
    FocusScope.of(context).unfocus();
    await ref
        .read(profileProvider.notifier)
        .save(
          Profile(
            name: _name.text.trim(),
            age: int.tryParse(_age.text.trim()),
            gender: _gender,
            university: _university.text.trim(),
            course: _course.text.trim(),
            year: _year,
            about: _about.text.trim(),
          ),
        );
    if (mounted) {
      setState(() => _saved = ref.read(saveFailedProvider).isEmpty);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(widget.saved),
                  const SizedBox(height: 28),
                  Text('What others see', style: text.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _name,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Name',
                      counterText: '',
                      errorText: _showErrors
                          ? Profile.nameError(_name.text)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _UniversityField(_university, _universityFocus),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _course,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Class or course',
                      hintText: 'CSE, section B',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Year', style: text.titleSmall),
                  const SizedBox(height: 4),
                  _Choices(
                    options: years,
                    selected: _year,
                    onSelected: (year) => setState(() {
                      _year = year;
                      _saved = false;
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _about,
                    maxLength: 120,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'About you',
                      hintText: 'Always up for chai',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Only you see this', style: text.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _age,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Age',
                      errorText: _showErrors
                          ? Profile.ageError(_age.text)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Gender', style: text.titleSmall),
                  const SizedBox(height: 4),
                  _Choices(
                    options: genders,
                    selected: _gender,
                    onSelected: (gender) => setState(() {
                      _gender = gender;
                      _saved = false;
                    }),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.paddingOf(context).bottom + 12,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: _save,
                child: Text(_saved ? 'Saved' : 'Save profile'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Suggests universities as you type, but takes any name.
class _UniversityField extends StatelessWidget {
  const _UniversityField(this.controller, this.focus);

  final TextEditingController controller;
  final FocusNode focus;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => RawAutocomplete<String>(
      textEditingController: controller,
      focusNode: focus,
      optionsBuilder: (typed) {
        final words = typed.text.trim().toLowerCase();
        if (words.isEmpty) return const [];
        return universities
            .where((name) => name.toLowerCase().contains(words))
            .where((name) => name != typed.text)
            .take(4);
      },
      fieldViewBuilder: (_, controller, focus, onSubmitted) => TextField(
        controller: controller,
        focusNode: focus,
        maxLength: 60,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => onSubmitted(),
        decoration: const InputDecoration(
          labelText: 'University or college',
          counterText: '',
        ),
      ),
      optionsViewBuilder: (_, pick, options) => Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Material(
            color: const Color(0xFF43362C),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: box.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final name in options)
                    ListTile(title: Text(name), onTap: () => pick(name)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Header extends ConsumerWidget {
  const _Header(this.profile);

  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final me = ref.watch(currentStudentProvider);
    final been = ref.watch(historyProvider).where((h) => !h.calledOff);
    final hosted = been.where((h) => h.host == me).length;
    return Row(
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: mint,
            borderRadius: BorderRadius.circular(26),
          ),
          child: profile.hasName
              ? Text(
                  profile.name.characters.first.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: text.headlineLarge?.copyWith(color: ink),
                )
              : const Icon(Icons.waving_hand_rounded, color: ink, size: 36),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.hasName ? profile.name : 'Who are you?',
                style: text.headlineSmall,
              ),
              const SizedBox(height: 4),
              if (profile.university.isNotEmpty)
                Text(
                  profile.university,
                  style: text.titleSmall?.copyWith(color: gold),
                ),
              Text(
                '${been.length - hosted} joined, $hosted hosted',
                style: text.bodyMedium?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Chips to pick one from. Tapping the picked one again clears it.
class _Choices extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final option in options)
        ChoiceChip(
          label: Text(option),
          selected: option == selected,
          onSelected: (picked) => onSelected(picked ? option : null),
        ),
    ],
  );
}
