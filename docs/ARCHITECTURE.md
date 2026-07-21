# Architecture

WakeBranch is a menu-bar-only AppKit application split into two Swift Package
Manager targets.

## Runtime flow

```text
NSWorkspace runningApplications (KVO)
                 │
                 ▼
         VSCodeDetector
                 │ editor running?
                 ▼
           WakePolicy ◀── enabled preference
                 │
       ┌─────────┴─────────┐
       ▼                   ▼
SleepAssertion.acquire  SleepAssertion.release
       │                   │
       └─────────┬─────────┘
                 ▼
          Menu-bar status
```

`WakeBranchCore` contains the editor matcher, pure wake policy, and IOKit power
assertion. `WakeBranch` contains the AppKit lifecycle, menu, accessibility
metadata, local preferences, and `SMAppService` launch-at-login integration.

## Power behavior

The app holds `kIOPMAssertionTypePreventUserIdleSystemSleep` at
`kIOPMAssertionLevelOn`. This prevents automatic idle system sleep while still
allowing display sleep. The assertion is released when the editor exits, the
user pauses WakeBranch, or the app terminates.

An IOKit assertion belongs to the process that created it. If WakeBranch
crashes or is force-quit, macOS removes the assertion; the machine cannot be
left permanently awake by a stale lock.

## Application observation

WakeBranch observes `NSWorkspace.runningApplications` through KVO. Apple notes
that launch notifications omit background and `LSUIElement` applications;
watching the running-application collection is complete and avoids a recurring
polling timer.

## Trust boundaries

- No network client is linked or implemented.
- No Accessibility, Automation, Full Disk Access, or administrator permission
  is required.
- No project or editor content is inspected.
- There are no third-party runtime dependencies.
- Release secrets exist only in GitHub Actions and are never embedded in the app.
