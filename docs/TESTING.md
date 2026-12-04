# Testing checklist

## Non-destructive checks

Run as a normal user:
```bash
bash -n ubuntu-server-security.sh
bash tests/test-cli.sh
shellcheck --severity=error ubuntu-server-security.sh tests/test-cli.sh
```

The CLI test suite checks only help, version and rejected inputs, not host configuration.

## Disposable VM integration tests (not yet performed)

Use fresh test VMs for each Ubuntu release you want to claim support for. Take a snapshot before each scenario and ensure provider console access.

1. Record the OS release, SSH configuration, UFW status and listening ports.
2. Connect on SSH TCP/22 and run the setup. Verify exit code and warnings.
3. Verify a second IPv4 and (where assigned and reachable) IPv6 SSH connection before closing the first session.
4. Verify UFW lists 22/TCP, 80/TCP, 443/TCP and 443/UDP for both address families. Check with an external test machine and consider the provider firewall.
5. Verify the sshd Fail2Ban jail, AppArmor status, APT timers, unattended-upgrade simulation, logrotate and TRIM if supported.
6. Run the script twice; check that default rules are not duplicated and config backups are created.
7. Test existing UFW rules and an extra service port (expect the script to skip UFW when it isn't allowlisted).
8. Test a nonstandard SSH port (expect refusal without intentionally migrating the port).
9. Test a host where IPv6 netfilter is unavailable (expect firewall skip with warning).
10. Test --skip-firewall, --allow and --auto-reboot options on a disposable VM.
11. If Docker is installed, inspect externally reachable published ports separately; UFW alone is not sufficient.

Record each VM version, provider, architecture, result and relevant sanitized diagnostics. Do not claim live compatibility until the relevant scenarios pass.
