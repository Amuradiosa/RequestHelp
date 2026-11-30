# Request Help

The Request help screen and the config handling behind it, for the Trustonic Senior iOS take-home.

## Build and run

- Xcode 27.2 (latest stable), iOS 27.2 simulator.
- Open `Request Help.xcodeproj`, pick the **Request Help** scheme and an iPhone simulator, and press ⌘R.
- The app opens on the **Help Demo** screen.

## Test

Press ⌘U. The scheme runs both test targets:

- `HelpDomainTests` (in the `HelpDomain` package): config model, validation, localisation and action selection.
- `Request HelpTests` (app): the config store and refresh rules, the Request help view model, and the integration test.

## Project layout

- `Packages/HelpDomain`: domain logic (config model, validation, choosing the action, localisation). Doesn't import UIKit or SwiftUI.
- `Request Help/Data`: config service protocol, mock service, bundled and saved config, `ConfigStore` actor.
- `Request Help/URLOpening`: URL and app opening protocol and its real implementation.
- `Request Help/RequestHelpScreen`: Request help screen, install sheet, help page, view model.
- `Request Help/DemoScreen` and `Request Help/DemoConfigs`: demo screen and one demo config per use case.
- `Request Help/EventLog`: event log.

## The mock service

There's no real network. `ConfigService` is a protocol; the app uses `MockConfigService`.

- The mock holds a list of `MockResponse`s. Each fetch uses the next one; the last one is reused.
- Each response has a config (`configData`), an optional `version` override, a `delay` and a `fails` flag.
- Every fetch goes through `ConfigStore`, which validates the config and only applies it if it isn't older than the current one.

### Driving it from the demo screen

1. **Pick a config.** Tapping a row in **Config** sets the mock's next response to that demo config. Nothing changes yet.
2. **Pull to refresh.** The mock returns the picked config, and the store applies, ignores or rejects it. The badge shows the applied version and the **Log** shows the outcome.
3. **Open Request help.** Shows the screen with the config that's current at that moment.

The app also refreshes on launch and when it comes back to the foreground.

| Row | Use case |
|---|---|
| Partner app | App not installed (the simulator has no partner app): install sheet, Install opens the App Store page |
| Partner app, no App Store ID | Install opens the App Store home |
| Help page | Page opens inside the app; Done returns to Request help |
| Call support | The dialer opens (not available on the simulator) |
| No action | Title and message, no button |
| Feature off | Help unavailable screen, no button |
| Missing translation | With the simulator in Spanish: all text in Spanish, except Install app in English |
| Invalid config | Corrupt JSON: rejected, last good config stays |
| Older refresh finishes last (v8 after 1 s, v6 after 3 s) | Pull to refresh twice quickly: stays on v8, log shows v6 ignored as older |

To test another language, change the simulator's language in Settings, then reopen the app.

The demo configs are all version 7 (the same as the bundled config), so you can switch between them. Once v8 has been applied, they're ignored as older; delete and reinstall the app to start again.

## URL and app opening

- `URLOpening` is a protocol with `open(_:)` and `openAppStorePage(appStoreId:)`.
- `SystemURLOpener` uses `UIApplication.shared.open`. A partner app counts as installed if opening its URL scheme succeeds; if it fails, the install sheet shows.
- The App Store isn't available on the simulator, so the in-app App Store page is faked: it's logged as "App Store page faked" in the event log.
- If the in-app page fails to load, the App Store app opens on the product page instead (`itms-apps://`).
- Tests use `FakeURLOpener`, which records every URL and decides what succeeds. That's how "App installed" and "App Store page fails to load" are tested.

## AI tools

- **Claude (Anthropic), through Claude Code:**
  - Breaking the brief down into a plan and tickets, each with acceptance criteria.
  - Writing the code and tests one ticket at a time.
  - Exploring alternative approaches and weighing their trade-offs before choosing one.
- I made the design decisions, kept the scope to the brief, and corrected the output where needed (for example, replacing the deprecated `canOpenURL` and fixing Swift concurrency warnings properly rather than silencing them).
- Every change was code reviewed, built and tested before it was committed.
- Timing-sensitive tests were run repeatedly to rule out flakiness, and the build was kept at zero warnings.
