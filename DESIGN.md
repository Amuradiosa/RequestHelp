# Design

## How do you make sure an older or corrupt refresh can never replace a newer good config?

- **Chosen: a `ConfigStore` actor that is the only place the current config changes.** Every refresh (launch, foreground, pull to refresh) calls the same `refresh()`.
- Inside it, the only `await` is the fetch. Validate, compare version, replace and save all happen after it, in one step with no suspension point, so two refreshes can't interleave between the check and the write.
- Validation runs first: a corrupt or invalid config is rejected before its version is even looked at, so it can never replace the last good one.
- Then the version check: a config older than the current one is ignored, whatever order the refreshes finish in. Only an applied config is saved.
- **Actor over a serial `DispatchQueue`:** native to Swift Concurrency, the compiler checks the isolation, and there's no manual locking.
- **Version check on apply over cancelling earlier refreshes:** cancelling still races (a cancelled fetch may already have its data), and it would throw away a newer result that happened to start first.
- **Trade-off:** a config with the same version as the current one is applied, so a tenant can't rely on "same version means no change".

## How do you stop a new config changing the screen while it's open?

- **Chosen: a snapshot.** When Request help opens, it reads the store's current config once and builds its view model from that value.
- The view model holds the chosen action and the resolved strings, and has no reference to the store, so a refresh that lands while the screen is open can't reach it.
- The next time the screen opens it reads the store again and shows the new config.
- **Over observing the store and ignoring changes while visible:** a snapshot makes it impossible by construction, rather than relying on a flag being checked everywhere.
- **Trade-off:** someone who leaves the screen open sees the old config until they reopen it, which is what the brief asks for.

## Where does the repeated-tap guard live, and why there?

- **Chosen: in `RequestHelpViewModel.buttonTapped()`.** A tap is ignored (and logged) while an action is opening, or while the install sheet or help page is showing.
- The view model runs on the main actor, and the flag is set before the first `await`, so a second fast tap always sees it.
- **Over `.disabled` on the button:** a fast second tap can arrive before the view re-renders, and it can't be unit tested.
- **Over the URL opener:** it only knows about URLs, not the install sheet or the help page.
- One place covers all three outcomes (app, page, sheet) and is unit tested without UI.
- **Trade-off:** the guard depends on the sheet and page flags being cleared when they close, which SwiftUI's bindings do.

## How did you split the code into modules, and what would you change with more time?

- **`HelpDomain` Swift package:** config model, validation, choosing the action and localisation. Foundation only, no UIKit or SwiftUI, and depends on nothing in the app.
- **App target:** data (config service, mock, `ConfigStore`, bundled and saved config), URL opening, the Request help screen, the demo screen and the event log. It depends on `HelpDomain`, not the other way round.
- Side effects sit behind protocols (`ConfigService`, `URLOpening`), so tests use a mock service and a fake URL opener.
- **Trade-off:** the data layer lives in the app target, which kept the setup small; its tests run as app-hosted tests rather than fast package tests.
- **With more time:**
  - Move the data layer into its own package, so it's reusable and its tests run without the app.
  - Present the real in-app App Store page (`SKStoreProductViewController`) instead of the faked step.
  - A real network service with retry and backoff.
  - A controllable clock for the timing tests instead of short real delays.
  - UI or snapshot tests for Dynamic Type, VoiceOver and dark mode.
  - Keep the event log between launches.
