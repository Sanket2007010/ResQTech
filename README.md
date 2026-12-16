# ResQTech 2.0 · Preparedness center

[GitHub Pages demo](https://sanket2007010.github.io/ResQTech/) · [Architecture and audit](ARCHITECTURE.md) · [Changes](CHANGELOG.md)

ResQTech is a Flutter portfolio project for practicing emergency reporting and earthquake preparedness. This branch implements the first development milestone. The public demo follows the deployed main branch and may differ from these screenshots.

**Educational simulation only. No messages, dispatch, location collection or emergency service integration.**

## Try the standalone app

1. Choose **Simulate alert**. The app records a randomly generated ID and UTC timestamp locally.
2. Open **History**, restart the app or reload the same browser origin, then delete the simulation. Clearing app or site storage also erases history.
3. Add up to three fictional contacts. Names stay in memory for the session.
4. Open **Learning** to take and retry the original earthquake quiz. Hospital search and first-aid learning open external websites on request and require connectivity.

The interface follows the system appearance initially. Use the sun or moon button to switch themes for this session. Desktop navigation switches to a bottom bar on smaller screens.

![Desktop dashboard in light mode](docs/desktop.png)

<img src="docs/mobile.png" width="320" alt="Phone dashboard in dark mode">

Screenshots are Flutter widget renders using Roboto and Material Icons.

## Architecture and stack

```mermaid
flowchart LR
  App[Flutter Material app] --> Dashboard
  App --> Lesson[Team 20 lesson and quiz]
  App --> History
  Dashboard --> Controller[HistoryController]
  History --> Controller
  Controller --> Repo[HistoryRepository]
  Repo --> Local[SharedPreferencesAsync]
  Dashboard --> Links[URL launcher]
```

Dart, Flutter Material 3, ChangeNotifier, UUID v4, shared preferences and URL Launcher power the demo. GitHub Actions builds and publishes Flutter Web.

## Run and verify

Tested locally with Flutter 3.35.4 and Dart 3.9.2. Run commands from the directory containing pubspec.yaml. Use an Android emulator or connected device with Flutter's Android toolchain for Android testing.

```sh
flutter pub get
flutter run -d chrome
# Alternatively, select an Android device from flutter devices
flutter devices
flutter run -d <device-id>
```

```sh
dart format lib/main.dart lib/features lib/services test
flutter analyze
flutter test
flutter build web --release --base-href /ResQTech/
```

Unit tests use a test preferences implementation and real JSON serialization. Widget tests exercise simulations, quiz scoring, contacts, theme switching and navigation. For a device smoke test, save a simulation, close and reopen the app, verify the same short ID, delete it, and restart again. Also verify behavior with network access disabled after loading.

## Backend configuration

The default entry point needs no server, secrets or Firebase account. There is no Node backend to configure in this milestone. The [architecture notes](ARCHITECTURE.md) describe the proposed API and roles.

The original connected prototype remains separate in `lib/main_connected.dart`. To explore it in isolation, use your own Firebase project, sandbox data and reviewed access rules. See `lib/firebase_options.dart` for the compile-time settings. Supply your own platform sign-in configuration and Android google-services.json if required. Never commit credentials or place server secrets in a Flutter build. The connected screens and their educational material have not been validated for real use.

## Deployment

Keep GitHub Pages configured to use GitHub Actions. After review and approval, merging into main triggers the existing **Flutter portfolio demo** workflow. It resolves dependencies, tests, builds using the repository base path and deploys build/web. Check the workflow and the demo URL after deployment. Avoid manually dispatching a feature branch because the workflow also supports manual publication.

## Limitations and roadmap

Preferences hold small, non-sensitive practice logs. They can be cleared and are unsuitable for confidential data or critical delivery. Simultaneous tabs may overwrite each other's changes. Web cold starts can require connectivity. Android device behavior and live Pages deployment need independent verification.

Next priorities are the full dashboard redesign, cached USGS radar, consent-based reporting and passport, branching training, command tools and an optional backend. Mesh, image assessment, family check-ins and additional languages remain planned. No live data or delivery is simulated as confirmed.


## Credits and licensing

Original team repository: https://github.com/tejastarte001/Team20_ResQTech

No standalone license was found in the uploaded snapshot. Confirm redistribution permission with the original team before publishing. If you contributed to Team 20, describe your actual contribution accurately in your resume and here. The ZIP snapshot does not contain Git commit history; use an authorized fork if preserving Git history is important. No author or contribution is inferred from the ZIP.

Flutter application adapted from the collaborative [Team20_ResQTech repository](https://github.com/tejastarte001/Team20_ResQTech), source snapshot `f1f13b039a24de57e10e47e55179a2169efeffe4`. Credit belongs to the original Team 20 contributors. This copy contains a sanitized, standalone demo and the original connected-mode source with integrations removed or detached. It is not a claim of sole authorship.
