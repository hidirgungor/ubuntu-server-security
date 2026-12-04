# Changelog

## [1.0.0] - 2026-12-04

### Added

- Ubuntu unattended security and stable package updates, recurring APT maintenance.
- UFW IPv4/IPv6 firewall with SSH on TCP/22, web and HTTP/3 rules.
- Basic SSH hardening, Fail2Ban SSH protection and AppArmor activation.
- Journal limits, log rotation and conditional weekly TRIM.
- Configuration backups and diagnostic summary.
- Optional Caddy stable updates, automatic reboot, extra firewall ports and firewall bypass option.
- English, Turkish, German, French and Spanish README documentation and localized main CLI messages.
- GitHub Actions static checks, CLI tests and contributor documentation.

### Known limitations

- Live integration tests across supported Ubuntu releases and hosting providers are still pending.
- The script does not migrate a nonstandard SSH port, configure a provider firewall, guarantee Docker port isolation, or disable password/root authentication.
