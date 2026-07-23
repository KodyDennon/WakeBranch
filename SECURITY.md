# Security Policy

## Supported versions

Security fixes are provided for the latest published release.

## Reporting a vulnerability

Use GitHub's **Report a vulnerability** button in the repository Security tab
to open a private security advisory. Please include the affected version,
macOS version, reproduction steps, impact, and any proposed mitigation.

Do not open a public issue for a vulnerability that could put users at risk.
You can expect an initial acknowledgement within seven days. Disclosure timing
will be coordinated after the report is validated and a fix is available.

## Release integrity

WakeBranch does not use a paid Apple Developer ID certificate or Apple's
notarization service. macOS therefore identifies downloaded releases as coming
from an unknown developer and may require explicit approval in Privacy &
Security before first launch.

Every release disk image is still protected by:

- a build from the public tagged commit in GitHub Actions;
- an ad-hoc code signature that detects changes inside the app bundle;
- a published SHA-256 checksum;
- GitHub build provenance tied to the repository, commit, and workflow.

Verify both the checksum and provenance before overriding macOS security. For
the strongest independent assurance, inspect the source and run `make install`
locally.
