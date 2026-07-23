# Release runbook

Official releases are built by `.github/workflows/release.yml` from tags matching
`vMAJOR.MINOR.PATCH`. The workflow uses only GitHub-hosted infrastructure and
does not require an Apple Developer Program membership or Apple secrets.

## What users can download

- Every push to `main`, pull request, or manual CI run builds
  `WakeBranch-ci-macos-universal.dmg` as a GitHub Actions artifact retained for
  14 days.
- Every valid version tag publishes
  `WakeBranch-MAJOR.MINOR.PATCH-macos-universal.dmg` and its `.sha256` file as
  permanent GitHub Release downloads.

Each DMG contains an Apple silicon and Intel app plus an Applications shortcut
for normal drag-to-install behavior. The app has an ad-hoc code signature. The
version-tag workflow additionally publishes GitHub build provenance tied to the
repository, tagged commit, and workflow run.

## Why macOS displays a warning

WakeBranch is free and open source and does not use a paid Developer ID
certificate or Apple's notarization service. An ad-hoc signature checks bundle
integrity but does not establish an Apple-registered developer identity.

macOS may block the downloaded app on first launch. After verifying the
checksum and provenance, users who trust the release can open **System Settings
→ Privacy & Security** and select **Open Anyway**. Apple documents this process
in [Open a Mac app from an unknown developer](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac).

The README also gives a direct terminal path after the user drags WakeBranch to
Applications and verifies the release:

```sh
sudo xattr -dr com.apple.quarantine /Applications/WakeBranch.app
open /Applications/WakeBranch.app
```

Building with `make install` is an alternative for users who prefer to compile
the tagged source themselves.

## One-time GitHub setup

1. Create the public `KodyDennon/WakeBranch` repository.
2. Push `main` and confirm the CI workflow succeeds.
3. Enable GitHub private vulnerability reporting.
4. Keep Actions permissions enabled for artifact attestations and release
   creation. The workflow requests only `contents`, `id-token`, and
   `attestations` permissions.
5. Optionally enable immutable releases after the first successful release.

No repository secrets are required.

## Release checklist

1. Update `CHANGELOG.md` and move Unreleased entries to the new version/date.
2. Run the full local gate:

   ```sh
   make lint
   make test
   make build
   VERSION=1.0.0 ./scripts/package-release.sh
   cd build/dist
   shasum -a 256 -c WakeBranch-1.0.0-macos-universal.dmg.sha256
   ```

3. Confirm the installed app transitions between waiting and active states.
4. Confirm the display is still permitted to sleep.
5. Review the diff and merge through CI.
6. Create and push the release tag:

   ```sh
   git tag -s v1.0.0 -m "WakeBranch 1.0.0"
   git push origin v1.0.0
   ```

7. Watch the Release workflow through tests, universal build, bundle
   verification, checksum generation, provenance attestation, and GitHub
   Release publication.
8. Download the public disk image and checksum into the same directory, then
   verify:

   ```sh
   shasum -a 256 -c WakeBranch-1.0.0-macos-universal.dmg.sha256
   hdiutil verify WakeBranch-1.0.0-macos-universal.dmg
   gh attestation verify WakeBranch-1.0.0-macos-universal.dmg \
     --repo KodyDennon/WakeBranch
   ```

## Local release rehearsal

The exact application and packaging scripts used by GitHub can be rehearsed
locally:

```sh
VERSION=1.0.0 BUILD_NUMBER=1 ./scripts/build-app.sh
VERSION=1.0.0 ./scripts/package-release.sh
```

The release workflow contains no paid signing fallback, certificate import,
notarization upload, or hidden credential requirement.
