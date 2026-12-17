# ResQTech 2.0 · Preparedness center

[GitHub Pages demo](https://sanket2007010.github.io/ResQTech/) · [Architecture and audit](ARCHITECTURE.md) · [Changes](CHANGELOG.md)

ResQTech is a Flutter portfolio project for practicing emergency reporting and earthquake preparedness. This branch adds earthquake data, resource planning and network simulation to the standalone app. The public demo follows the deployed main branch and may differ from these screenshots.

**Educational simulation only. No messages, dispatch, location collection or emergency service integration.**

## Response tools

| Tool | Demonstration | Engineering focus |
|---|---|---|
| ResQ Radar | Fetch a weekly catalog, filter by place, interval and magnitude, then tap a marker for details. | HTTP, GeoJSON validation, offline caching and interactive geospatial rendering |
| Relief planner | Load an example or enter requests for three camps. Save locally and export nine allocation rows. | Integer allocation under constraints and CSV sharing |
| ResQ Mesh | Change relay connections while advancing a packet one step at a time. | Discrete event simulation, duplicate suppression and return receipts |

![Radar showing a cached USGS catalog](docs/radar.png)

Radar uses the [USGS GeoJSON summary feed](https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php) on demand. The timestamp belongs to the source. The screenshot records one snapshot and does not update. The bundled coastline comes from [Natural Earth 1:110m land](https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_110m_land.geojson). Map rendering uses flutter_map and latlong2. No tile service or GPS permission is needed. Opening an OpenStreetMap or USGS link sends the selected event location or ID to that site.

See the [project demonstration guide](docs/DEMO.md) for experiments, expected results and limitations.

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
  App --> Radar --> USGS[USGS weekly catalog]
  Radar --> Local
  Dashboard --> Planner[Relief planner] --> Local
  Dashboard --> Mesh[Mesh simulator]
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

Future work includes consent-based reporting and passport, branching training, a connected command center, physical peer networking, image assessment, family check-ins and additional languages. The current simulator sends no packets to real devices. The planner has no connection to real camps.


## Credits and licensing

Original team repository: https://github.com/tejastarte001/Team20_ResQTech

No standalone license was found in the uploaded snapshot. Confirm redistribution permission with the original team before publishing. If you contributed to Team 20, describe your actual contribution accurately in your resume and here. The ZIP snapshot does not contain Git commit history; use an authorized fork if preserving Git history is important. No author or contribution is inferred from the ZIP.

Flutter application adapted from the collaborative [Team20_ResQTech repository](https://github.com/tejastarte001/Team20_ResQTech), source snapshot `f1f13b039a24de57e10e47e55179a2169efeffe4`. Credit belongs to the original Team 20 contributors. This copy contains a sanitized, standalone demo and the original connected-mode source with integrations removed or detached. It is not a claim of sole authorship.
