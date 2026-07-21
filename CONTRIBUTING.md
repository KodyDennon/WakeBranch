# Contributing

Thanks for helping improve WakeBranch. The project intentionally favors a
small, auditable feature set over becoming a general-purpose power manager.

## Before changing code

Open an issue for significant behavior or UI changes. Bug fixes, tests, and
documentation corrections can go directly to a pull request.

Contributions must:

- preserve the no-account, no-telemetry, no-network application model;
- avoid private APIs and privileged helpers;
- avoid Microsoft logos, icons, or other third-party brand assets;
- keep display sleep unchanged unless a future design explicitly scopes it;
- include tests for behavior changes;
- update user and operator documentation when contracts change.

## Local workflow

```sh
git clone https://github.com/KodyDennon/WakeBranch.git
cd WakeBranch
make format
make test
make build
```

Before opening a pull request:

```sh
make lint
make test
make build
git diff --check
```

## Pull requests

Keep commits focused and explain both the user impact and verification. By
submitting a contribution, you agree that it may be distributed under the MIT
License.
