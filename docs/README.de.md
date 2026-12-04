# Ubuntu Server Security — Ubuntu-Server absichern

[English](../README.md) | [Türkçe](README.tr.md) | Deutsch | [Français](README.fr.md) | [Español](README.es.md)

Ein Open-Source-Bash-Skript für die grundlegende Absicherung und automatische Wartung von Ubuntu-VPS-, VDS- und Cloud-Servern.

## Funktionen

- Tägliche Sicherheits- und reguläre Updates aus offiziellen Ubuntu-Paketquellen; wöchentliche APT-Cache-Bereinigung und Entfernung ungenutzter Kernelpakete.
- SSH auf TCP-Port 22, ohne bestehende Root- oder Passwort-Anmelderichtlinien zu ändern.
- UFW für IPv4 und IPv6: 22/TCP (SSH), 80/TCP (HTTP), 443/TCP (HTTPS), 443/UDP (HTTP/3).
- Fail2Ban: fünf fehlgeschlagene SSH-Anmeldungen in zehn Minuten; anfänglich eine Stunde Sperre, bei unterstützten Versionen ansteigend bis sieben Tage.
- AppArmor, logrotate, Journal-Aufbewahrung von 30 Tagen und 500 MiB Größenlimit für persistente Journale; wöchentlicher TRIM-Timer bei Unterstützung.
- Konfigurationssicherung und abschließender Systembericht.

## Installation

Voraussetzung ist eine unterstützte Ubuntu-Version mit systemd (z. B. 22.04, 24.04 oder 26.04 LTS), Root-/sudo-Zugriff und funktionierende APT-Quellen. Ein vorhandener SSH-Dienst muss bereits Port 22 nutzen. Bei Bedarf wird OpenSSH installiert; andere SSH-Ports werden nicht automatisch migriert. Vorher einen Snapshot erstellen und den Zugang zur Rettungskonsole prüfen.

```bash
git clone https://github.com/hidirgungor/ubuntu-server-security.git
cd ubuntu-server-security
less ubuntu-server-security.sh
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --lang de
```

| Option | Beschreibung |
| --- | --- |
| --lang en/tr/de/fr/es | Sprache für Hilfe und Fortschrittsmeldungen |
| --allow PORT/tcp oder PORT/udp | Zusätzlichen Port freigeben (wiederholbar) |
| --auto-reboot | Bei Bedarf um 04:00 Uhr Serverzeit neu starten |
| --caddy | Updates aus der vorhandenen offiziellen Caddy-Stable-Paketquelle |
| --skip-firewall | UFW unverändert lassen |
| --help / --version | Hilfe / Version |

Standardmäßig erfolgt kein automatischer Neustart. Systemausgaben und technische Diagnosen bleiben teilweise auf Englisch.

## Sicherheit und Prüfung

Vorhandene aktive UFW-Regeln und Standardrichtlinien bleiben erhalten. Bei unerwarteten offenen Listener-Ports, einer anderen aktiven Firewall oder fehlendem IPv6-Netfilter werden UFW-Änderungen übersprungen. --allow öffnet Ports für alle Quellen; nur bewusst öffentliche Dienste freigeben. Docker-Portfreigaben können UFW umgehen. Die Firewall des Providers separat prüfen.

```bash
sudo ufw status verbose
sudo fail2ban-client status sshd
systemctl list-timers --all apt-daily.timer apt-daily-upgrade.timer
sudo unattended-upgrade --dry-run --debug
sudo systemctl --failed
```

Exit-Code 0: ohne gemeldete Warnungen; 2: mit Warnungen; sonstige Nichtnullwerte: Fehler. Vor dem Schließen der bestehenden SSH-Verbindung eine neue Verbindung testen. Paketupdates können Dienste neu starten. Keine automatischen Ubuntu-Release-Upgrades, Docker-Image-Updates oder Datenbankänderungen. Konfigurationssicherung unter /root/ubuntu-vds-backup-*, kein vollständiges Backup.

Live-Integrationstests aller genannten Ubuntu-Versionen stehen noch aus. Zunächst in einer Test-VM ausführen. [Testplan](TESTING.md) · [Sicherheitsrichtlinie](../SECURITY.md) · [MIT-Lizenz](../LICENSE).

Unabhängiges Projekt ohne offizielle Unterstützung durch Canonical oder Ubuntu.
