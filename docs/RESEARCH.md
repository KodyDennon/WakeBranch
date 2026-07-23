# Research and design record

This document records the primary evidence used for the public release design.
It is not a substitute for the linked platform documentation.

## Power assertion

Apple defines `kIOPMAssertionTypePreventUserIdleSystemSleep` as preventing
automatic sleep caused by user inactivity while allowing the display to sleep.
Apple also states that power assertions are suggestions: macOS can still sleep
under low-power or thermal conditions. That matches WakeBranch's narrow goal
without promising closed-lid behavior.

- [IOPMAssertion types — Apple Developer](https://developer.apple.com/documentation/iokit/iopmlib_h/iopmassertiontypes)
- [Energy Efficiency Guide: determine when an app prevents sleep — Apple Developer](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/PrioritizeWorkAtTheAppLevel.html)

Apple recommends `pmset -g assertions` and Activity Monitor's Preventing Sleep
column for verification. Both are part of the release checklist.

## Editor observation

Apple documents that `didLaunchApplicationNotification` is not emitted for
background or `LSUIElement` apps and recommends KVO on `runningApplications`
when all application changes matter. WakeBranch therefore uses the KVO model
and no periodic process scan.

- [NSWorkspace didLaunchApplicationNotification — Apple Developer](https://developer.apple.com/documentation/appkit/nsworkspace/didlaunchapplicationnotification)

## Launch at login

`SMAppService.mainApp` is Apple's supported API for exposing the main app as a
login item. Registration remains subject to user approval and is visible in
macOS System Settings.

- [SMAppService mainApp — Apple Developer](https://developer.apple.com/documentation/servicemanagement/smappservice/mainapp)
- [SMAppService register() — Apple Developer](https://developer.apple.com/documentation/servicemanagement/smappservice/register%28%29)

## Distribution

Apple's frictionless direct-distribution path uses a paid Developer ID
Application signature and notarization. WakeBranch is intentionally distributed
without that paid identity: tagged releases are installable DMGs containing an
ad-hoc-signed app, plus a checksum and GitHub provenance. macOS can therefore
require the user to approve the app in Privacy & Security or remove its
quarantine attribute before first launch. Apple documents the manual override
for apps from unknown developers.

- [Signing Mac software with Developer ID — Apple Developer](https://developer.apple.com/developer-id/)
- [Notarizing macOS software before distribution — Apple Developer](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)
- [Customizing the notarization workflow — Apple Developer](https://developer.apple.com/documentation/security/customizing-the-notarization-workflow)
- [Open a Mac app from an unknown developer — Apple Support](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac)

GitHub artifact attestations provide verifiable build provenance tying an
artifact to its workflow, repository, commit, and event.

- [Workflow artifacts and attestations — GitHub Docs](https://docs.github.com/en/actions/concepts/workflows-and-actions/workflow-artifacts)

## Package and tests

Swift Package Manager provides a standard `swift build` and `swift test`
workflow. WakeBranch uses a dependency-free core target and XCTest coverage so
logic can be exercised separately from the menu process.

- [Swift Package Manager getting started — Swift.org](https://docs.swift.org/swiftpm/documentation/packagemanagerdocs/gettingstarted/)
- [SwiftPM testing — Swift.org](https://www.swift.org/documentation/server/guides/testing.html)

## Naming and trademarks

Research found an existing macOS sleep-prevention project marketed as “Code
Awake,” so the prototype was renamed WakeBranch before publication. Searches
of GitHub repository names and the public web found no software product named
WakeBranch as of July 22, 2026. That is a practical collision check, not a legal
trademark clearance opinion.

Microsoft permits truthful compatibility statements but prohibits unlicensed
use of its logos, product icons, and brand assets in third-party app identity.
WakeBranch therefore uses an original moon-and-branch icon and mentions Visual
Studio Code only in compatibility copy.

- [Microsoft Trademark and Brand Guidelines](https://www.microsoft.com/en-us/legal/intellectualproperty/trademarks)
- [Use of Microsoft copyrighted content](https://www.microsoft.com/legal/intellectualproperty/copyright/permissions)

## Comparable utilities

Established keep-awake utilities reinforce several expectations: clear status,
display-sleep clarity, immediate assertion cleanup, launch-at-login control,
and an explicit closed-lid limitation. WakeBranch intentionally stays smaller
than general trigger engines by activating only for supported editor builds.

- [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake)

## Resulting product constraints

- Prevent idle system sleep, never claim to defeat manual or lid-close sleep.
- Let the display sleep by default.
- Hold no assertion when the editor is absent or watching is paused.
- Require no protected permissions or privileged helper.
- Keep the app offline and dependency-free.
- Publish reproducible DMGs containing the ad-hoc-signed universal app, an
  Applications shortcut, checksums, and provenance.
- State the missing Apple identity and first-launch warning plainly.
- Use original branding and a plain compatibility disclaimer.
