# Countdown Widgets

A simple iOS app for tracking multiple countdowns to dates you care about, with
**home screen** and **lock screen** widgets. Each widget can be configured to show a
specific countdown. When a countdown reaches its date it shows a "Done" state.

Built with SwiftUI + WidgetKit. The app and widget share data through an App Group.

## Project structure

- `project.yml` — XcodeGen spec (app target + widget extension, App Group, signing)
- `Shared/` — `CountdownItem` model, `CountdownStore` (App Group storage), formatting helpers
- `App/` — SwiftUI app: list, add/edit form, detail view
- `Widget/` — WidgetKit extension: bundle, App Intents config, timeline provider, views
- `install_on_device.sh` — build + install on a connected iPhone (free Apple ID)

## Requirements

- Xcode 26+ (uses iOS 17+ App Intents widget configuration)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Generate the Xcode project

```sh
xcodegen generate
open CountdownWidgets.xcodeproj
```

Re-run `xcodegen generate` after editing `project.yml` or adding/removing files.

## Run on the simulator

Open in Xcode and run the `CountdownWidgets` scheme on any iPhone simulator, or use
`xcodebuild`. Add a countdown with the **+** button.

## Install on your iPhone (free Apple ID)

1. Xcode → **Settings → Accounts → +** → Apple ID, sign in.
2. Connect your iPhone via cable and tap **Trust**.
3. Run:
   ```sh
   TEAM_ID=XXXXXXXXXX ./install_on_device.sh
   ```
   (Find your Team ID in Xcode → Settings → Accounts, or in the project's
   Signing & Capabilities tab.)
4. On the iPhone, trust the developer under **Settings → General → VPN & Device
   Management**, then open **Countdowns**.
5. Add widgets: long-press the home screen or lock screen → add **Countdown** →
   long-press the widget → **Edit Widget** to pick which countdown it shows.

> **Note:** Free Apple ID builds expire after ~7 days; re-run the install to refresh.

## App Group

Both targets use `group.us.sandboxx.CountdownWidgets`. If you change the bundle ID
prefix, update the group ID in `Shared/CountdownStore.swift`, both `*.entitlements`
files, and `SelectCountdownIntent.swift` accordingly.
