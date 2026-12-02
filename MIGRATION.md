# Cordova to Capacitor transition

The general Meteor migration workflow is maintained in the core
[Capacitor documentation](https://github.com/meteor/meteor/blob/capacitor-integration/v3-docs/docs/about/native-stack/capacitor-mobile.md#migrate-from-cordova).
That guide is part of Meteor's `capacitor-integration` branch and
[core integration PR](https://github.com/meteor/meteor/pull/14633). This document
records the changes, setup and validation specific to this example.

The `main` branch remains a Cordova example. The separate `capacitor-migration`
branch is the destination for this experimental transition, preserving the same
application behavior so the native integrations can be compared.

The Cordova baseline is [PR #3](https://github.com/CloudByGalaxy/welcome-meteor-cordova/pull/3)
at `b6f4f8bb614e1c3b53e4d5c2941791736a5a9015`, including its Meteor 3.6.1 upgrade
and two Maestro flows. Keep that baseline pinned when examining the migration
diff. Bring shared application fixes and tests from Cordova into the transition
branch as maintenance continues.

## Experimental Meteor dependency

This branch requires the Meteor checkout from
[meteor/meteor#14633](https://github.com/meteor/meteor/pull/14633), with matching
local `@meteorjs/capacitor` and `@meteorjs/rspack` packages. Stock Meteor 3.6.1
does not provide this integration merely because the app installs Capacitor npm
dependencies.

The checkout manages Capacitor 9 and accepts a packed companion whose installed
version satisfies the app's range and [Meteor's minimum](https://github.com/meteor/meteor/commit/fdc184325e143f1a7e51209b76c467743436343e).
Classic sets `plugins.CapacitorMeteorWebApp.startupTimeout` to 60000 milliseconds
to preserve its Cordova startup deadline. The published `0.2.0-alpha.1` predates
this setting. Follow the [checkout setup](README.md#getting-started) to install
both archives after `npm ci`, then rebuild the native app.

## Preserved behavior and configuration

| Cordova baseline | Capacitor transition |
|---|---|
| React, Konsta and Tailwind UI | Same components, styling and counter behavior; no application source rewrite. |
| Mongo collection and `links` publication | Same server/data code and subscription. Native smoke still waits for a published link. |
| InAppBrowser 6.0.0 in `.meteor/cordova-plugins` | The same plugin is installed through npm. `Info.jsx` retains its `_system` call and browser fallback. |
| Generated native ID | Explicit `appId: 'com.idq61wlm3rjzi.weftp5pcclxr'`; `.meteor/.id` is unchanged. |
| Android version `0.0.1`, code `1` | Preserved in `android/app/build.gradle`. |
| iOS marketing/build versions `0.0.1` | Preserved in the maintained Xcode project. |
| `WebAppStartupTimeout = 60000` | Set `plugins.CapacitorMeteorWebApp.startupTimeout: 60000` in `capacitor.config.js`. |
| `LoadUrlTimeoutValue = 60000` | Retained as historical Cordova configuration. It has no automatic mapping to this bundled WebView startup. |
| Generated Cordova native project | Maintained `android/` and `ios/` source; generated assets, plugin wrappers and caches are ignored. |
| Original Mocha and Maestro tests | Preserved. Additional external-browser/return and real HCP checks run separately. |

The original `mobile-config.js`, `.meteor/cordova-plugins` and platform entries
remain available as a Cordova reference. Capacitor does not translate the mobile
configuration or install plugins from that list. Its plugin discovery uses npm.
The classic brand uses the native template icons and splash assets. The original
Cordova application had no custom branding assets to migrate.

The `.meteor/` metadata in this branch was adapted using the checkout's existing
`meteor create --from` setup before adding `capacitor`. The `none` release and
source package selections describe this experimental checkout setup. They are
not a general instruction to remove an existing app's package constraints.

## Direct Capacitor 9 update, 2026-12-02

The starting installation on each device was the unchanged PR #3 checkout
`b6f4f8bb614e1c3b53e4d5c2941791736a5a9015`, built with the same Meteor
checkout as the successor. Classic installed directly over Cordova on Android;
no intermediate Capacitor build or uninstall was involved.

| Check | Android 14, API 34 | iOS 17.5, iPhone 15 Simulator |
|---|---|---|
| Cordova baseline | Both original Maestro flows passed. | Both original Maestro flows passed. |
| Before replacement | Read back `cordova-9-upgrade-20261202` from the private file and from `localStorage` at `http://localhost:12792`. | Read back the same marker from `Library/Application Support` and from the running WebView at `http://localhost:12792`. |
| Replace with Capacitor 9 classic | `adb install -r` succeeded. The SHA-256 signer, first-install time, app ID, version `0.0.1` and version code `1` matched. | Blocked before installation. |
| After replacement | The private file retained its value. At `http://localhost`, the running Capacitor WebView returned `null` for the same key. Both original Maestro flows passed. | Neither probe has a post-update result. |
| External browser and return | InAppBrowser opened `docs.meteor.com` in Chrome. Returning to classic retained the counter, which incremented again. | Blocked before launch. |
| Bundled hot code push | The manifest changed, the updated title appeared without reinstalling, and a cold launch retained it. The counter worked and the original title and published link returned after source restoration. | Blocked before launch. |
| Orbit co-installation | Both package IDs were installed. The Orbit APK reported `Welcome Orbit`; its WebView passed the original smoke flow while classic remained installed. | The `Orbit` scheme resolved; co-installation was not tested. |
| Signed release artifact | `meteor build --packageType=bundle` exported a classic release AAB using a disposable verification key. JDK 21 verified the signature. | Device archive and signed IPA export were blocked before signing. |

The origin includes the port. The earlier Android result below used a different
Cordova origin; it does not establish that local storage survives this direct
upgrade. Reinstalling the original Android Cordova build over classic made its
key readable again. Repeating the replacement with the HCP-fixed classic build
again returned `null`; the private file and first-install time still matched.
An app with device-only data needs a tested transfer path.

The two server and two client Mocha cases passed. `cap sync ios` included
InAppBrowser 6, `CapacitorCordova`, the local Capacitor source package and the
Meteor plugin. Xcode resolved both `App` and `Orbit`. Capacitor 9 requires
Xcode 27; the test Mac has Xcode 26.3 on macOS 26.0.1, and Xcode 27.0 requires
macOS 26.6. There is no Capacitor 9 iOS launch, HCP, co-installation, device
archive or signed IPA result from this host. Provisioning was not reached.

## Historical Capacitor 8 validation, 2026-11-16

These are executed local results, not a claim of GitHub CI coverage. The native
checks used an Android API 34 emulator and an iOS 26.2 Simulator. The prepared
toolchain used Node 22.14.0, Meteor's Node 26.13.0, JDK 21.0.13, Android SDK 36,
Xcode 26.3 and Maestro 2.12.1.

| Check | Result |
|---|---|
| Cordova baseline's two Maestro flows | Pass separately on Android and iOS. |
| Same two flows after migration | Pass separately on Android and iOS, with the original assertions and wait bounds. |
| External browser and return | Pass on both platforms: open the docs URL externally, return without stopping the app, retain counter state and increment again. |
| Real HCP | Pass on both platforms: observe a changed server manifest, activate the downloaded title change without reinstalling, cold-launch it, exercise the counter, restore the source and verify the original screen. |
| Original Mocha tests | Two server and two browser cases pass, with zero failures. The local run supplied the existing checkout's Playwright driver. |
| Browser smoke | UI, publication links, counter, theme and web fallback pass. The web fallback call is intercepted; native browser behavior has its own flow. |
| System UI | Light/dark screenshots inspected on both targets. Controls and system text remain visible around status and gesture areas. |
| Debug artifact and identity | Android APK signature verification passes. Both native apps report the intended ID and version settings. |

Run Meteor workflow modes sequentially in the same app copy. A concurrent Mocha
command overwrote a generated native client entry during the initial attempt.
Restarting the native workflow restored it. The first counter check also raced
an initial update; the settled app passed the unchanged suite. Establish native
and DDP readiness before checking transient counter state. Separate source
copies are needed for concurrent Meteor build/test commands.

Use a backend URL reachable by the selected platform. An initial iOS attempt
received an update advertising Android's `10.0.2.2` address; rerunning the native
Cordova workflow with a shared LAN address passed both unchanged flows. No
assertion was weakened or test timeout increased to recover these runs.

## Reproduce the application checks

Follow the [README setup](README.md#getting-started), including both local npm
package archives from the integration checkout. Leave one native Meteor command serving
the backend and run Maestro from a second terminal. Complete the test device's
initial browser setup before the external-browser flow.

```bash
npm run test:native:smoke -- --platform android --device emulator-5554
npm run test:native -- --platform android --device emulator-5554
npm run test:native:migration -- --platform android --device emulator-5554
npm run test:native:hcp -- --platform android --device emulator-5554 --server http://localhost:3000
```

Run the equivalent commands separately with `--platform ios` and the selected
simulator UDID. The HCP helper's `--server` URL is reached from the host running
the test; the app's configured mobile URL must be reachable from the device.
HCP reports go to `.native-test-results/`. Its temporary source change is
restored, and unexpected concurrent source edits are preserved and reported.

## In-place update from Cordova

On 2026-11-28, the classic **Capacitor 8** debug build replaced the installed PR #3
Cordova build on each device, without an uninstall or data reset. Before the
update, the test placed a file in the app's private data directory and wrote a
test value to `localStorage` from the running Cordova WebView. After replacement,
it read the file and asked the running Capacitor WebView for the same key.

| Check | Android 14, API 34 emulator | iOS 17.5, iPhone 15 Simulator |
|---|---|---|
| Replacement | `adb install -r` accepted the same debug signer, application ID and version code. The first-install time stayed the same. | `simctl install` replaced the app under the same bundle ID and build version. |
| App-private file | Retained. | Retained in `Library/Application Support`. |
| WebView local storage | Both apps used `http://localhost`. Capacitor read the value Cordova wrote. | Cordova used `http://localhost:12792` on this installation. The Capacitor WebView used `capacitor://localhost` and returned `null` for the key. |
| Original Maestro flows | Both passed after replacement, including a published link and two counter increments. | Both passed after replacement with the same assertions. |

Reinstalling the original Cordova build over Capacitor on the iOS Simulator
made the original value readable again at the same HTTP origin. The counter
resets on launch, so its Maestro flow alone cannot detect this storage change.
An iOS app with device-only records needs a transfer path for those records.
An app that can recover its state from the server can test signing in again and
restoring it.

Both successor builds included `startupTimeout: 60000` in their packaged
configuration. The matching Meteor runtime passed 64 iOS tests, 34 Android
instrumentation tests and 10 JavaScript tests, including native rollback checks
with a short configured timeout.

## Release signing

For Capacitor 9, the classic debug APK used the same certificate as the independently
built Cordova APK. Separately, a classic release build used a disposable Gradle
signing configuration. The exported AAB matched Gradle's output byte for byte,
and `jarsigner -verify -strict` verified 477 manifest-listed entries against that
certificate. The disposable key was not used for the in-place update.

The historical Capacitor 8 classic Android build passed release signing with a disposable upload key.
The APK passed Android's v2 and v3 signature checks. For the AAB, both the
native Gradle signing configuration and Capacitor's keystore settings produced
a bundle in which JDK 21 verified all 466 payload entries against the expected
certificate. The exported AAB matched Gradle's output byte for byte.
[Verified Meteor revision](https://github.com/meteor/meteor/commit/57a9ac5f34c71dbd68bac2cd21d0dbf27b54865d)

## Remaining validation

- Export a signed IPA on a Mac or CI runner configured with the app owner's
  Apple development team, distribution signing identity and provisioning.
- Install a release-signed successor with an increased build number over a
  distributed Cordova app to verify signing continuity and persistent state.
- Check authentication, offline records, permissions, keychain access and
  entitlements in apps that use them. For iOS, include a direct update from
  an older release for users who skip intermediate versions.
- Android 16 edge-to-edge behavior was not exercised on the API 34 emulator.

## Build the two brands

The default `classic` brand keeps the Cordova app ID, display name, and launcher icon. The `orbit` brand installs alongside it as **Welcome Orbit**, with a ringed-planet icon.

| APP_BRAND | Android flavor | iOS scheme | Installed app ID |
|-----------|----------------|------------|------------------|
| classic | classic | App | com.idq61wlm3rjzi.weftp5pcclxr |
| orbit | orbit | Orbit | com.idq61wlm3rjzi.weftp5pcclxr.orbit |

Run one command at a time from the app directory with the integration checkout. Stop the development server before switching brands so Meteor reloads the configuration and synchronizes the selected bundle.

```sh
APP_BRAND=classic meteor run android --mobile-server http://10.0.2.2:3000
APP_BRAND=orbit meteor run android --mobile-server http://10.0.2.2:3000
APP_BRAND=classic meteor run ios
APP_BRAND=orbit meteor run ios
```

The same environment variable selects the flavor or scheme for `meteor build`. Android owns the application ID and versions in `android/app/build.gradle`, and Orbit overrides its label and launcher resources in `android/app/src/orbit/`. The two Xcode targets share the SwiftUI entry point, bridge view, launch screen, Capacitor package and web assets. Each target defines its bundle ID, display name, version and icon set in the App project.

In the earlier Capacitor 8 run on Android API 34 and iOS 26.2, both brands installed side by side and passed the WebView smoke flow. Classic also passed the live update, cold launch and restoration checks on both platforms.
