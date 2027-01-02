import 'package:material_ui/material_ui.dart';

/// A number of people with a button on each side to change it.
class PeopleStepper extends StatelessWidget {
  const PeopleStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      ),
      IconButton.outlined(
        tooltip: 'Fewer people',
        onPressed: value > min ? () => onChanged(value - 1) : null,
        icon: const Icon(Icons.remove),
      ),
      const SizedBox(width: 8),
      IconButton.outlined(
        tooltip: 'More people',
        onPressed: value < max ? () => onChanged(value + 1) : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
