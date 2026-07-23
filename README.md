<p align="center">
  <img src="Assets/AppIcon-1024.png" width="160" alt="WakeBranch icon: a mint branch crossing a moon">
</p>

<h1 align="center">WakeBranch</h1>

<p align="center">
  A native macOS menu-bar utility that keeps your Mac awake while<br>
  Visual Studio Code is open—and gets out of the way when it is not.
</p>

## Why WakeBranch

Long builds, remote sessions, and development servers should not disappear
because macOS reached its idle-sleep timer. WakeBranch watches for Visual
Studio Code and holds one native macOS power assertion only while the editor is
running. It does not move the pointer, change Energy Saver settings, keep the
display lit, or install a privileged helper.

- **Automatic:** starts and stops with the editor.
- **Native:** Swift, AppKit, IOKit, and ServiceManagement; no third-party runtime.
- **Efficient:** event-driven application observation with no polling loop.
- **Private:** no account, analytics, network requests, or collected data.
- **Transparent:** open source, reproducible builds, checksums, and release provenance.
- **Universal:** supports Apple silicon and Intel Macs on macOS 13 or later.

## Install

Download the universal `.dmg` installer and `.sha256` file from
[GitHub Releases](https://github.com/KodyDennon/WakeBranch/releases), then verify
the checksum:

```sh
shasum -a 256 -c WakeBranch-0.1.0-macos-universal.dmg.sha256
```

Open the DMG and drag **WakeBranch** onto the **Applications** shortcut. Because
the app is free and intentionally not Apple-notarized, macOS may block its first
launch. After verifying the checksum and trusting the source, allow and open it
from Terminal:

```sh
sudo xattr -dr com.apple.quarantine /Applications/WakeBranch.app
open /Applications/WakeBranch.app
```

WakeBranch is free and open source, and release builds are intentionally not
Developer ID-signed or Apple-notarized. The terminal command above removes only
the downloaded-app quarantine attribute; use it only after verifying the release.

You can also build and install directly from source:

```sh
git clone https://github.com/KodyDennon/WakeBranch.git
cd WakeBranch
make install
```

WakeBranch installs to `~/Applications/WakeBranch.app` and opens immediately.
Select **Launch at Login** from its menu to make the behavior persistent across
restarts.

## How it behaves

| WakeBranch | Visual Studio Code | Result |
|---|---|---|
| Enabled | Running | Prevent automatic idle system sleep |
| Enabled | Not running | Use normal macOS sleep settings |
| Paused | Either | Use normal macOS sleep settings |

The display can still dim, lock, or turn off. A manual Sleep command, closing a
MacBook lid, low-power conditions, and thermal safeguards remain under macOS
control. Power assertions are requests to the operating system, not a way to
bypass hardware safety behavior.

Supported editor builds:

- Visual Studio Code Stable (`com.microsoft.VSCode`)
- Visual Studio Code Insiders (`com.microsoft.VSCodeInsiders`)
- Code - OSS (`com.visualstudio.code.oss`)

## Privacy and security

WakeBranch reads the public bundle identifiers of running applications to find
supported editor builds. It does not inspect projects, files, windows, terminal
contents, keystrokes, or network traffic. See [PRIVACY.md](PRIVACY.md) and
[SECURITY.md](SECURITY.md).

Release builds must pass tests, formatting checks, universal-architecture and
bundle verification, SHA-256 generation, and GitHub artifact attestation. The
app receives a local ad-hoc code signature so macOS can verify its bundle has
not changed, but that signature does not identify an Apple-registered developer.

CI also packages an ad-hoc-signed `WakeBranch-ci-macos-universal.dmg` artifact on every push to
`main`, pull request, or manual workflow run. Version tags publish the permanent
release download; see [the release runbook](docs/RELEASING.md).

## Development

Requirements: macOS 13 or later and the current stable Xcode command-line
tools.

```sh
make test      # XCTest suite, including a real IOKit assertion probe
make lint      # Swift formatting validation
make build     # universal ad-hoc-signed .app in build/
make install   # build, install, and open the app
```

The project uses Swift Package Manager and has no external dependencies. Read
[CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request and
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the runtime design.

## Uninstall

1. Turn off **Launch at Login** in the WakeBranch menu.
2. Quit WakeBranch.
3. Move `~/Applications/WakeBranch.app` to the Trash.
4. Optionally remove its preferences:

```sh
defaults delete dev.kodydennon.WakeBranch
```

## Project status

WakeBranch is deliberately narrow: one editor-aware trigger, one sleep
assertion, and a small native menu. See [CHANGELOG.md](CHANGELOG.md) for release
history and [docs/RESEARCH.md](docs/RESEARCH.md) for the evidence behind its
technical and product decisions.

## License and trademarks

WakeBranch is available under the [MIT License](LICENSE).

WakeBranch is an independent project and is not affiliated with, endorsed by,
or sponsored by Microsoft. Microsoft and Visual Studio Code are trademarks of
the Microsoft group of companies. No Microsoft logo, icon, or other graphical
brand asset is included in WakeBranch.
