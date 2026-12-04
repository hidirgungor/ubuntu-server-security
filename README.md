# Ubuntu Server Security

**Open-source Ubuntu server hardening and automated system maintenance for VPS, VDS and cloud servers.**

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Bash](https://img.shields.io/badge/language-Bash-4EAA25)
![IPv4%20%2B%20IPv6](https://img.shields.io/badge/firewall-IPv4%20%2B%20IPv6-orange)
[![CI](https://github.com/hidirgungor/ubuntu-server-security/actions/workflows/ci.yml/badge.svg)](https://github.com/hidirgungor/ubuntu-server-security/actions/workflows/ci.yml)

![Ubuntu Server Security: automated VPS, VDS and cloud server hardening with IPv4 and IPv6 firewall](assets/social-preview.png)

**Languages:** English | [Türkçe](docs/README.tr.md) | [Deutsch](docs/README.de.md) | [Français](docs/README.fr.md) | [Español](docs/README.es.md)

Ubuntu Server Security is a standalone Bash script that configures recurring Ubuntu security updates, a dual-stack UFW firewall, SSH protection, Fail2Ban, AppArmor and system maintenance. It is designed for administrators managing web servers, VPS instances and cloud infrastructure.

## Features

| Feature | Default behavior |
| --- | --- |
| Ubuntu security and stable updates | Daily unattended updates from official Ubuntu repositories |
| SSH security | TCP port 22; basic hardening without changing root or password authentication policies |
| UFW firewall | IPv4 and IPv6 rules; default incoming deny on previously inactive UFW |
| Fail2Ban | 5 SSH failures in 10 minutes, initial 1-hour ban; incremental bans up to 7 days on compatible versions |
| AppArmor | Enable the service on compatible hosts |
| APT maintenance | Weekly cache autoclean and unused kernel package removal |
| Log maintenance | Logrotate; persistent journal target of 500 MiB and retention of 30 days |
| Disk maintenance | Weekly TRIM timer when discard support is detected |
| Caddy updates | Optional; existing stable APT repository only |
| Automatic reboot | Off by default; optional at 04:00 server local time |
| Backup and reporting | Configuration backup and final diagnostic report |

## Requirements

- A supported Ubuntu release with systemd, such as Ubuntu 22.04, 24.04 or 26.04 LTS.
- Root or sudo access, working APT repositories, and sufficient disk space.
- Existing SSH service must use TCP port 22. A missing OpenSSH server is installed; nonstandard SSH ports are not automatically migrated.
- A provider snapshot and access to the provider's recovery console are strongly recommended.

Live integration testing across all listed Ubuntu releases and providers has not yet been performed. The script is intended for supported Ubuntu releases, not WSL, containers without systemd, or all Linux distributions.

## Quick start

Clone the repository after it is published, inspect the script, and run:

```bash
git clone https://github.com/hidirgungor/ubuntu-server-security.git
cd ubuntu-server-security
less ubuntu-server-security.sh
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh
```

Keep the existing terminal open and test a second SSH connection before logging out.

### Options

| Option | Purpose |
| --- | --- |
| `--lang en\|tr\|de\|fr\|es` | Localize the help menu and main progress messages |
| `--allow PORT/tcp\|PORT/udp` | Explicitly allow an extra port, repeatable |
| `--auto-reboot` | Opt in to required reboots at 04:00 local server time |
| `--caddy` | Allow updates from the existing official Caddy stable APT repository |
| `--skip-firewall` | Skip UFW changes |
| `--help` | Display available options |
| `--version` | Print the version |

```bash
# Turkish interface
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --lang tr

# Caddy updates and automatic reboot
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --caddy --auto-reboot

# Explicitly allow a WireGuard VPN service
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --allow 51820/udp

# Configure maintenance without touching the firewall
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --skip-firewall
```

English is the default. System-command output, technical diagnostics and some warnings remain in English to ensure consistent parsing. With --auto-reboot enabled, the configured time follows the server's existing timezone.

## IPv4 and IPv6 firewall

UFW sets `IPV6=yes` and creates matching IPv4 and IPv6 rules where IPv6 netfilter is available.

| Port | Protocol | Service |
| --- | --- | --- |
| 22 | TCP | SSH |
| 80 | TCP | HTTP |
| 443 | TCP | HTTPS |
| 443 | UDP | HTTP/3 (QUIC) |

The script preserves existing active UFW policies and rules. It skips firewall changes when unexpected non-loopback listeners, an active conflicting firewall service or unavailable IPv6 netfilter are detected. Review the report and use --allow only for services intentionally exposed to all IPv4 and IPv6 sources. Existing restrictive rules can take precedence over new rules.

UFW does not allocate IPv6 addresses or configure the provider firewall. Docker-published ports can bypass UFW; inspect container port bindings and cloud firewall rules separately. Do not expose private database ports merely to clear a warning.

## Verify installation

```bash
sudo ufw status verbose
sudo fail2ban-client status sshd
systemctl list-timers --all apt-daily.timer apt-daily-upgrade.timer
sudo unattended-upgrade --dry-run --debug
sudo systemctl --failed
```

Exit status: 0 = completed without reported warnings; 2 = completed with warnings; other nonzero exit = error. Review all output, including warnings and existing configuration precedence.

## Safety and scope

- No automatic Ubuntu release upgrade, Docker image update, database modification or Docker prune.
- Existing third-party update policies remain in place; Caddy is opt-in for this script.
- Package upgrades can restart individual services. Full host reboot is disabled by default.
- The script does not disable root or password authentication, nor guarantee protection against all threats. Configure SSH key authentication and application security separately.
- Backup files are stored under `/root/ubuntu-vds-backup-*`. These are configuration backups, not full server backups.
- Test in a disposable VM first. See [testing checklist](docs/TESTING.md) and [security policy](SECURITY.md).

## Contributing

Bug reports, compatibility tests, translations and security improvements are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md), [CHANGELOG.md](CHANGELOG.md) and [SECURITY.md](SECURITY.md).

## License

[MIT License](LICENSE). This independent project is not affiliated with or endorsed by Canonical, Ubuntu, Docker or Caddy.

## References

- [Ubuntu security updates](https://documentation.ubuntu.com/security/security-updates/)
- [Ubuntu UFW manual](https://manpages.ubuntu.com/manpages/focal/man8/ufw.8.html)
- [Docker packet filtering and firewalls](https://docs.docker.com/engine/network/packet-filtering-firewalls/)
- [Fail2Ban](https://github.com/fail2ban/fail2ban)
