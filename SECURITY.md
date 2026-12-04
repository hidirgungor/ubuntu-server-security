# Security policy

## Supported versions

The latest tagged release (starting with v1.0.0) is the intended target for security fixes. This does not promise a service-level agreement or vulnerability-free software.

## Reporting a vulnerability

Please use GitHub's private vulnerability reporting feature (Security → Advisories → Report a vulnerability) if it is enabled. Do not post exploit details, secrets, SSH keys, IP addresses or production logs publicly. If private reporting is unavailable, contact the repository maintainer privately to arrange a secure reporting channel.

Include the release version, Ubuntu version, virtualization environment, a minimal reproduction, expected and observed behavior, and potential impact. Redact credentials and identifying host data.

## Operational security

This script runs as root and modifies services and firewall rules. Review the source, take a snapshot, test in a disposable VM and keep a recovery console available. The script preserves existing SSH authentication methods and does not replace a full security audit, regular backups or application-level defenses. Docker-published ports may bypass UFW.

The project is provided as-is under the MIT license.
