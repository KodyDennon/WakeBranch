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

Official release archives are:

- signed with a Developer ID Application certificate;
- built with the hardened runtime and a secure timestamp;
- notarized by Apple and stapled with the notarization ticket;
- accompanied by a SHA-256 checksum;
- associated with GitHub build provenance.

If any of those checks are missing, treat the artifact as a development build,
not an official release.
