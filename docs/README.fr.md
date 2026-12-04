# Ubuntu Server Security — Sécurisation des serveurs Ubuntu

[English](../README.md) | [Türkçe](README.tr.md) | [Deutsch](README.de.md) | Français | [Español](README.es.md)

Un script Bash open source pour renforcer la sécurité et automatiser la maintenance des VPS, VDS et serveurs cloud Ubuntu.

## Fonctionnalités

- Mises à jour quotidiennes de sécurité et de paquets stables depuis les dépôts Ubuntu officiels ; nettoyage hebdomadaire du cache APT et suppression des noyaux inutilisés.
- SSH sur le port TCP 22, sans modifier les politiques de connexion root ou par mot de passe.
- Pare-feu UFW IPv4 et IPv6 : 22/TCP, 80/TCP, 443/TCP et 443/UDP (HTTP/3).
- Fail2Ban : cinq échecs SSH en dix minutes, blocage initial d'une heure et prolongation jusqu'à sept jours sur les versions compatibles.
- AppArmor, logrotate, conservation des journaux pendant 30 jours et limite persistante de 500 Mio ; TRIM hebdomadaire si disponible.
- Sauvegarde de la configuration et rapport de contrôle final.

## Installation

Utilisez une version Ubuntu prise en charge avec systemd (par exemple 22.04, 24.04 ou 26.04 LTS), un accès root/sudo et des dépôts APT fonctionnels. Le service SSH existant doit écouter sur le port 22. OpenSSH est installé s'il est absent ; les ports SSH personnalisés ne sont pas migrés automatiquement. Effectuez un instantané et vérifiez l'accès à la console de secours.

```bash
git clone https://github.com/hidirgungor/ubuntu-server-security.git
cd ubuntu-server-security
less ubuntu-server-security.sh
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --lang fr
```

| Option | Fonction |
| --- | --- |
| --lang en/tr/de/fr/es | Langue de l'aide et des messages de progression |
| --allow PORT/tcp ou PORT/udp | Autoriser un port supplémentaire (répétable) |
| --auto-reboot | Redémarrer si nécessaire à 04 h, heure du serveur |
| --caddy | Mises à jour du dépôt stable officiel Caddy déjà configuré |
| --skip-firewall | Ne pas modifier UFW |
| --help / --version | Aide / version |

Le redémarrage automatique est désactivé par défaut. Certaines sorties et alertes techniques restent en anglais.

## Sécurité et vérification

Les règles et politiques UFW actives existantes sont conservées. Les modifications UFW sont ignorées si des ports inattendus, un autre pare-feu actif ou l'absence de netfilter IPv6 sont détectés. --allow ouvre un port à toutes les sources IPv4 et IPv6. Les ports publiés par Docker peuvent contourner UFW ; vérifiez aussi le pare-feu de l'hébergeur.

```bash
sudo ufw status verbose
sudo fail2ban-client status sshd
systemctl list-timers --all apt-daily.timer apt-daily-upgrade.timer
sudo unattended-upgrade --dry-run --debug
sudo systemctl --failed
```

Code 0 : terminé sans avertissement signalé ; 2 : terminé avec avertissements ; autre code non nul : erreur. Testez une nouvelle session SSH avant de fermer l'ancienne. Les paquets mis à jour peuvent redémarrer des services. Aucune migration automatique de version Ubuntu, mise à jour d'image Docker ni modification de base de données. Sauvegarde de configuration dans /root/ubuntu-vds-backup-* ; ce n'est pas une sauvegarde complète.

Les tests d'intégration sur toutes les versions citées restent à effectuer. Testez d'abord dans une VM dédiée. [Plan de test](TESTING.md) · [Politique de sécurité](../SECURITY.md) · [Licence MIT](../LICENSE).

Projet indépendant, non affilié à Canonical ou Ubuntu.
