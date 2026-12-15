# ResQTech — Emergency Preparedness Portfolio Demo

Flutter application adapted from the collaborative [Team20_ResQTech repository](https://github.com/tejastarte001/Team20_ResQTech), source snapshot `f1f13b039a24de57e10e47e55179a2169efeffe4`. Credit belongs to the original Team 20 contributors. This copy contains a sanitized, standalone demo and the original connected-mode source with integrations removed or detached. It is not a claim of sole authorship.

**Educational prototype only. Not an emergency response service. No real messages or emergency dispatch.**

## Demo features

- Simulate emergency alert creation, view and delete session-local records.
- Add and remove up to three fictional sample contacts, without collecting phone numbers.
- Open hospital search and first-aid resources in an external browser on request.
- Explore an earthquake preparedness module and a scored quiz with local feedback.
- Responsive Flutter Material interface; no account or credentials needed for the default demo.

## Technology

Flutter, Dart, Material, URL Launcher. The original connected-mode architecture also contains Firebase Authentication, Firestore, geolocation, learning modules and teacher/student screens. These are not enabled in the public demo.

## Run locally

Install a current stable Flutter SDK compatible with Dart ^3.8.1, then run:

```sh
flutter pub get
flutter run -d chrome
flutter test
flutter build web --release
```

## Publish on GitHub Pages

Create a repository called `ResQTech` in your account (only if authorized to redistribute the team code). Copy this folder's contents to the repository root. Push the files to the `main` branch. In the repository's **Settings → Pages → Build and deployment**, select **GitHub Actions**. Run the **Flutter portfolio demo** workflow from the Actions tab. The included workflow tests and builds Flutter Web with the repository's base path and publishes the build artifact. The final URL is displayed by the deployment job. A conventional project URL is `https://YOUR_USERNAME.github.io/ResQTech/`.

## Original connected mode (optional; not deployment-ready)

`lib/main_connected.dart` preserves the original Firebase-based app flow. It is deliberately not used for the public demo. To develop this mode, configure a new Firebase project you control, enable only needed authentication providers, supply your own web/Android Firebase options with `--dart-define` (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_AUTH_DOMAIN`), and configure platform-specific sign-in credentials locally. For Android, add your own `android/app/google-services.json` if required. Configure and audit Firestore access rules, role assignment, data consent and backend services before any use; no production rules are provided here. Never deploy the connected mode with real student or emergency data without review. First-aid content and other legacy screens are not medically or operationally validated.

## Security and cleanup

- Removed original Firebase project settings, Google sign-in client ID, Google Maps key, Gemini/Groq keys and team's cloud function URLs.
- Removed SMS/WhatsApp sending code and false message-delivery claims.
- Replaced direct hospital API integration with an external map search and AI review with deterministic quiz feedback.
- Default demo stores only fictional contacts and simulation records in memory; nothing is uploaded.
- Added local config ignores and a GitHub Pages workflow. Original owners should revoke/rotate exposed credentials; cleaning this snapshot does not remove keys from the original repository or history.

## Credits and licensing

Original team repository: https://github.com/tejastarte001/Team20_ResQTech

No standalone license was found in the uploaded snapshot. Confirm redistribution permission with the original team before publishing. If you contributed to Team 20, describe your actual contribution accurately in your resume and here. The ZIP snapshot does not contain Git commit history; use an authorized fork if preserving Git history is important. No author or contribution is inferred from the ZIP.

## Validation status

Source-level checks and credential-pattern scanning were performed when preparing this snapshot. Flutter SDK was unavailable in that environment, so compilation, widget tests and live deployment have not been verified. Run the included workflow and inspect its results before advertising a live demo.
