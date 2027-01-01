import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import 'look.dart';

/// One circle per spot: a face for everyone going, an outline for each spot
/// still open. You can see how full it is before reading a number.
class Seats extends StatelessWidget {
  const Seats({
    super.key,
    required this.going,
    required this.maxPeople,
    required this.me,
  });

  final List<Student> going;
  final int maxPeople;
  final Student me;

  static const _mostCircles = 6;

  @override
  Widget build(BuildContext context) {
    // Big groups get a few faces and a count, so they still fit on one line.
    final everySeatFits = maxPeople <= _mostCircles;
    final faces = everySeatFits || going.length < _mostCircles
        ? going
        : going.take(_mostCircles - 1).toList();
    final hidden = going.length - faces.length;

    return Semantics(
      label: '${going.length} of $maxPeople people going',
      excludeSemantics: true,
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (final student in faces)
            _PopIn(
              key: ValueKey(student.id),
              child: Face(student, isMe: student == me),
            ),
          if (hidden > 0) _Circle(fill: Colors.white, text: '+$hidden'),
          if (everySeatFits)
            for (var i = going.length; i < maxPeople; i++) const _Circle(),
        ],
      ),
    );
  }
}

/// A student's initial in a circle. Yours is dark so you can spot it.
class Face extends StatelessWidget {
  const Face(this.student, {super.key, required this.isMe});

  final Student student;
  final bool isMe;

  @override
  Widget build(BuildContext context) => _Circle(
    fill: isMe ? ink : Colors.white,
    textColor: isMe ? Colors.white : ink,
    text: isMe ? 'You' : student.name.characters.first,
  );
}

class _Circle extends StatelessWidget {
  const _Circle({this.fill, this.text = '', this.textColor = ink});

  /// Null for an open spot, which is only an outline.
  final Color? fill;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: fill,
      border: fill == null
          ? Border.all(color: ink.withValues(alpha: 0.4), width: 1.5)
          : null,
    ),
    child: Text(
      text,
      // The circle has a fixed size, so its text does too.
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        color: textColor,
        fontSize: text.length > 2 ? 10.5 : 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Grows a face into place when someone joins.
class _PopIn extends StatelessWidget {
  const _PopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.4, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 350),
    curve: Curves.easeOutBack,
    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    child: child,
  );
}
