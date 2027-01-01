# Campus Hangouts

A Flutter app for spontaneous plans on campus. See what's starting in the next
few hours, join with one tap, or start something yourself.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```sh
flutter pub get
flutter run            # on a connected phone, emulator or simulator
flutter run -d chrome  # or in the browser
```

Run the tests with `flutter test`.

There is no backend or login. You are "You", and the other students are sample
data placed around the current time, so the feed has something in it at any hour.
Your changes are saved on the device.

## What it does

- **Feed:** hangouts starting in the next 6 hours, soonest first, with place,
  start time and spots left.
- **Posters:** each hangout is a bright card whose colour and picture come from
  its title, so "chai" is yellow with a cup and "football" is green with a ball.
  One circle per spot shows how full it is.
- **Create:** a live preview of your poster, then title, place, start
  time and group size, with shortcuts for the places used most in the past week.
- **Join and leave:** spots update right away. Full or started hangouts can't be
  joined. Leaving has an Undo.

Small additions that weren't in the brief:

- "You're going" at the top of the feed, which stays until 30 minutes after the
  start for anyone running late.
- Filters for food, sport, study and chill.
- Tap a card to see who's going.
- An optional "how will they find you" line, such as "table by the window".
- The host takes one spot and can call the hangout off, but can't leave it.

## How the code is organised

| Folder | What's in it |
| --- | --- |
| `lib/models` | The hangout, the join and leave rules, and the create form's rules. Plain Dart. |
| `lib/data` | Saving to the device, and the sample week. |
| `lib/state` | Riverpod. `HangoutsNotifier` is the only thing that changes hangouts. |
| `lib/widgets/look.dart` | The colours and pictures for each kind of plan. |
| `lib/screens`, `lib/widgets` | What you see. |

- **One source of truth.** The notifier holds the list of hangouts. The feed,
  your plans and the popular places are all worked out from it.
- **Spots left is never stored.** It is the group size minus the people going,
  so the two can't disagree.
- **The join rule is checked on tap, not only when the button is drawn.** A
  hangout can fill up or start while the screen is open.
- **Time is a provider.** Tests set the clock, and the feed refreshes every 15
  seconds.

With a real backend, the server would need to make the final check on the last
spot, because two phones can tap Join at the same moment.

Fonts are [Gabarito](https://github.com/naipefoundry/gabarito) and
[Figtree](https://github.com/erikdkennedy/figtree), both under the SIL Open Font
License. The licences are in `assets/fonts`.

## Product note

<!-- TODO before submitting: write this section yourself, one page at most. -->

**Who I built this for**

_To be written._

**One thing I decided that the brief didn't say, and the option I turned down**

_To be written._

**What I'd build next, and the number that would tell me it worked**

_To be written._

**What I left out on purpose**

_To be written._
