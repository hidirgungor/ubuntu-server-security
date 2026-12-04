# Contributing

All contributions are welcome, including bug reports, documentation, translations, compatibility testing, and improvements to security and reliability.

## Workflow

1. Fork the repository and create a descriptive branch.
2. Keep changes focused and preserve safe defaults (especially remote SSH access).
3. Run the checks below and, for changes that modify host settings, test in a disposable Ubuntu VM using the [test checklist](docs/TESTING.md).
4. Describe the change, compatibility and risks in your pull request.

```bash
bash -n ubuntu-server-security.sh
bash tests/test-cli.sh
shellcheck --severity=error ubuntu-server-security.sh tests/test-cli.sh
```

Do not run host-modifying setup commands in automated CLI tests. Documentation and translations should match the actual implementation. Do not commit credentials, snapshots, host-specific logs or IP addresses. Report security issues privately as described in [SECURITY.md](SECURITY.md).

By submitting a contribution, you agree that it may be distributed under the project's [MIT license](LICENSE).
