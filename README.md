# LudoArena

An original casual Ludo-inspired board game built with Flutter. This project uses its own name, visual identity and interface; it is not affiliated with or a copy of Ludo King.

## Current MVP
- Flutter Android app foundation
- Original LudoArena home screen
- Four-colour local board prototype
- Dice roll and token selection
- Basic turn rotation and computer-controlled turns

## Planned milestones
1. Complete standard Ludo rules: safe squares, captures, home lanes, exact finish and extra turns.
2. Improve board rendering, animations, accessibility and responsive layouts.
3. Add player-count selection and a stronger computer opponent.
4. Add online rooms and matchmaking with server-authoritative game state.
5. Add privacy-conscious analytics and Google AdMob test ads, then production ad configuration after policy review.
6. Add automated tests, release signing instructions and Play Store assets.

## Run locally
Install the Flutter stable SDK, then run:

```bash
flutter pub get
flutter run
```

## Android build
```bash
flutter build apk --release
flutter build appbundle --release
```

## Monetization
AdMob is not configured yet. Use Google's official test ad unit IDs during development. Never click live ads during testing. Production ads require an approved AdMob account, applicable consent/privacy disclosures and a reviewed Play Store release.

## Game integrity
This is a social game only. No cash stakes, paid entry to win cash, or cash prizes are part of the project.
