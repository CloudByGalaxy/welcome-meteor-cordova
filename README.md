# Welcome Meteor Cordova

A full-stack mobile application built with Meteor 3.6.1 and React 18, targeting iOS and Android via Cordova. Uses Konsta UI for native-looking components, Tailwind CSS 4 for styling, and Rspack for bundling.

## Capacitor transition

The default branch continues to use Cordova. An experimental Capacitor transition
is reviewed separately in [PR #4](https://github.com/CloudByGalaxy/welcome-meteor-cordova/pull/4).
While that PR is open, see its [preview branch](https://github.com/CloudByGalaxy/welcome-meteor-cordova/tree/capacitor-transition)
and [migration guide](https://github.com/CloudByGalaxy/welcome-meteor-cordova/blob/capacitor-transition/MIGRATION.md).
Reviewed migration changes land on the separate [`capacitor-migration` branch](https://github.com/CloudByGalaxy/welcome-meteor-cordova/tree/capacitor-migration).

The transition uses [PR #3's Meteor 3.6.1 and Maestro baseline](https://github.com/CloudByGalaxy/welcome-meteor-cordova/pull/3),
preserving the same application UI, server behavior and original test flows.
The [comparison against that pinned baseline](https://github.com/CloudByGalaxy/welcome-meteor-cordova/compare/b6f4f8bb614e1c3b53e4d5c2941791736a5a9015...capacitor-transition)
shows the native project, dependency and configuration changes.

PR #4 moves directly from Cordova to Capacitor 9 using the
[Meteor integration checkout](https://github.com/meteor/meteor/pull/14633) and
its packed npm dependencies. In the [direct update check](https://github.com/CloudByGalaxy/welcome-meteor-cordova/blob/capacitor-transition/MIGRATION.md#direct-capacitor-9-update-2026-12-02),
Android kept the classic app's private file and debug signing identity. The
WebView origin changed and the new app could not read the original local-storage
key. Classic passed the external-browser return and a real update through cold
launch; Orbit installed alongside it. The iOS Cordova probes were seeded, but
the Capacitor 9 successor requires Xcode 27. The guide keeps the previous
Capacitor 8 results separate. A [classic Android release bundle](https://github.com/CloudByGalaxy/welcome-meteor-cordova/blob/capacitor-transition/MIGRATION.md#release-signing)
passed signature verification with a disposable key. An upgrade signed with the
distributed Cordova app's production key still needs validation.

## Screenshots

| iOS | Android |
|-----|---------|
| ![iOS Light](screenshots/ios-light.png) | ![Android Light](screenshots/android-light.png) |
| ![iOS Dark](screenshots/ios-dark.png) | ![Android Dark](screenshots/android-dark.png) |

## Tech Stack

- **Meteor 3.6.1**: Full-stack framework with real-time data via DDP
- **React 18** — UI library
- **Konsta UI** — Mobile UI components with iOS/Material Design theming
- **Tailwind CSS 4** — Utility-first CSS
- **Rspack** — Bundler
- **MongoDB** — Database
- **Cordova** — Native mobile builds (iOS & Android)

## Prerequisites

- [Meteor](https://www.meteor.com)
- [Cordova Steps](https://docs.meteor.com/about/cordova.html)
- [Xcode](https://developer.apple.com/xcode/) (for iOS)
- [Android Studio](https://developer.android.com/studio) (for Android)

## Getting Started

Install dependencies:

```bash
meteor npm install
```

Run in the browser:

```bash
meteor run
```

Run on iOS simulator:

```bash
meteor run ios
```

Run on Android emulator:

```bash
meteor run android --mobile-server http://10.0.2.2:3000
```
