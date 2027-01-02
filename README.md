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

There is no backend or login. The other students are sample data placed around
the current time, and one of them joins or leaves something every 15 seconds or
so. Your changes are saved on the device.

## What it does

- **Plans:** hangouts starting in the next 6 hours, soonest first, with place, start
  time and spots left. Filter by food, sport, study, chill or other.
- **Start a plan:** title, place, start time and group size, with a live preview and
  shortcuts for the places used most in the past week.
- **Join and leave:** spots update right away. Full, started or called-off plans
  can't be joined. Leaving has an Undo.

Additions that weren't in the brief:

- **Ideas:** things people feel like doing that have no time or place yet. Swipe to
  show interest. Once enough people are in, any of them can make it a plan.
- **Details page:** who's going, with their class and year.
- **Edit or call off:** the host can change a plan without losing the people who
  joined. They can't make it smaller than the group that's already in.
- **Your plans:** what's coming up and everything you've been to. "Again" starts a
  new one with the same details.
- **Profile:** name, university, class, year and a line about you are shared. Age and
  gender are optional and stay on your phone.
- **Clash warning** when two plans start within 30 minutes of each other.
- **"You're going"** at the top of the feed until 30 minutes after the start, for
  anyone running late.
- An optional "how will they find you" line, such as "table by the window".

The look and the split between ideas and plans follow PRAiGO's own app and website.
The icon, drawings and code are made for this project.

## How the code is organised

| Folder | What's in it |
| --- | --- |
| `lib/models` | Hangouts, ideas, the profile, and the rules for joining, leaving and creating. Plain Dart. |
| `lib/data` | Saving to the device, and the sample campus. |
| `lib/state` | Riverpod. `HangoutsNotifier` is the only thing that changes hangouts, and `IdeasNotifier` the only thing that changes ideas. |
| `lib/screens`, `lib/widgets` | What you see. Colours and pictures are in `look.dart`. |

- **One source of truth.** The notifier holds the list of hangouts. The feed, your
  plans, your history and the popular places are all worked out from it.
- **Spots left is never stored.** It is the group size minus the people going, so
  the two can't disagree.
- **The join rule is checked on tap, not only when the button is drawn.** A hangout
  can fill up or start while the screen is open.
- **Private details can't leak.** `Profile` holds everything, and other students
  only ever get a `Student`, which has no age or gender.
- **The other students are one class.** `SampleCampus` stands in for the server, so
  it can be removed without touching the screens.
- **Time is a provider.** Tests set the clock, and the feed refreshes every 15
  seconds.

With a real backend, the server would need to make the final check on the last
spot, because two phones can tap Join at the same moment.

The font is [Plus Jakarta Sans](https://github.com/tokotype/PlusJakartaSans), under
the SIL Open Font License. The licence is in `assets/fonts`.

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
