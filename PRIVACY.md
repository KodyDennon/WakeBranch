# Privacy

WakeBranch does not collect, store, transmit, or sell personal data.

## Data the app accesses

WakeBranch asks macOS for the list of running applications and compares each
application's public bundle identifier or display name against a short,
hard-coded list of supported Visual Studio Code builds. This information stays
in memory and is never written to disk or sent anywhere.

The app stores two local preferences through `UserDefaults`:

- whether automatic editor watching is enabled;
- the launch-at-login state managed by macOS.

## Data the app does not access

WakeBranch does not inspect source code, project names, file paths, editor
windows, terminal sessions, keystrokes, clipboard data, credentials, contacts,
location, microphone, camera, or network traffic.

## Networking and telemetry

The application contains no networking code, analytics SDK, crash-reporting
SDK, advertising SDK, or update tracker. GitHub may collect its own standard
service data when you visit this repository or download a release; that is
outside the application.

## Removing local data

Quit WakeBranch and run:

```sh
defaults delete dev.kodydennon.WakeBranch
```

Last updated: July 22, 2026.
