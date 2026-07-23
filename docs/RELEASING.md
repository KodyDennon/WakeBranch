# Release runbook

Official releases are built by `.github/workflows/release.yml` from annotated or
lightweight tags matching `vMAJOR.MINOR.PATCH`.

## Download paths

- Every push to `main`, pull request, or manual CI run builds
  `WakeBranch-ci.zip` as a GitHub Actions artifact retained for 14 days. This is
  an ad-hoc-signed development build for testing.
- Every valid `vMAJOR.MINOR.PATCH` tag builds
  `WakeBranch-MAJOR.MINOR.PATCH-macos-universal.zip` and its `.sha256` file as
  permanent GitHub Release downloads. The workflow will publish them only after
  Developer ID signing, Apple notarization, ticket stapling, Gatekeeper
  assessment, and provenance attestation succeed.

## One-time setup

1. Enroll in the Apple Developer Program.
2. Create and export a **Developer ID Application** certificate as a password-
   protected `.p12` file.
3. Create an App Store Connect API key with notarization access and download
   its `.p8` file.
4. Enable GitHub private vulnerability reporting and artifact attestations.
5. Add these GitHub Actions secrets:

| Secret | Value |
|---|---|
| `APPLE_CERTIFICATE_BASE64` | Base64-encoded Developer ID `.p12` |
| `APPLE_CERTIFICATE_PASSWORD` | Password used to export the `.p12` |
| `APPLE_KEYCHAIN_PASSWORD` | Random CI-only temporary keychain password |
| `DEVELOPER_ID_APPLICATION` | Full signing identity shown by `security find-identity` |
| `APPLE_NOTARY_KEY_BASE64` | Base64-encoded App Store Connect `.p8` |
| `APPLE_NOTARY_KEY_ID` | App Store Connect API key ID |
| `APPLE_NOTARY_ISSUER_ID` | App Store Connect issuer ID |

Never store Apple credentials in the repository or a release artifact.

## Release checklist

1. Update `CHANGELOG.md` and move Unreleased entries to the new version/date.
2. Run `make lint`, `make test`, and `make build` on the current main branch.
3. Confirm the installed app transitions between waiting and active states.
4. Confirm the display is still permitted to sleep.
5. Review the diff and merge through CI.
6. Create and push the release tag:

   ```sh
   git tag -s v1.0.0 -m "WakeBranch 1.0.0"
   git push origin v1.0.0
   ```

7. Watch the Release workflow through signing, notarization, Gatekeeper
   assessment, checksum generation, provenance attestation, and GitHub Release
   publication.
8. Download the public archive on a separate Mac or clean user account and
   verify:

   ```sh
   shasum -a 256 -c WakeBranch-1.0.0-macos-universal.zip.sha256
   gh attestation verify WakeBranch-1.0.0-macos-universal.zip \
     --repo KodyDennon/WakeBranch
   spctl --assess --type execute --verbose=2 WakeBranch.app
   xcrun stapler validate WakeBranch.app
   ```

## Local release rehearsal

A local rehearsal produces an ad-hoc-signed archive. It validates packaging but
is not an official distributable release:

```sh
VERSION=1.0.0 BUILD_NUMBER=1 ./scripts/build-app.sh
VERSION=1.0.0 ./scripts/package-release.sh
```

The release workflow intentionally fails when signing or notarization secrets
are absent. It never silently publishes an unsigned fallback.
