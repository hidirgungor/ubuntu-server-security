#!/usr/bin/env bash
# Ubuntu Server Security | v1.0.0
# SPDX-License-Identifier: MIT
# For supported Ubuntu releases with systemd. SSH: TCP/22.
# Review before running as root. No secrets or host-specific identifiers.
set -Eeuo pipefail
export LC_ALL=C
export DEBIAN_FRONTEND=noninteractive
umask 077

VERSION=1.0.0
LANGUAGE=en
SHOW_HELP=false
SHOW_VERSION=false
AUTO_REBOOT=false
CADDY=false
SKIP_UFW=false
PORTS=(22/tcp 80/tcp 443/tcp 443/udp)
WARNINGS=0
BACKUP=""

msg() {
    local value index=0
    case "$LANGUAGE" in tr) index=1;; de) index=2;; fr) index=3;; es) index=4;; esac
    case "$1" in
        usage) value='Usage|Kullanım|Verwendung|Utilisation|Uso' ;;
        allow) value='Allow an extra service (repeatable)|Ek servis portuna izin ver (tekrarlanabilir)|Zusätzlichen Port erlauben (wiederholbar)|Autoriser un port supplémentaire (répétable)|Permitir un puerto adicional (repetible)' ;;
        reboot) value='Reboot if required at 04:00 local server time|Gerekirse sunucu yerel saatine göre 04.00’te yeniden başlat|Bei Bedarf um 04:00 Uhr Serverzeit neu starten|Redémarrer si nécessaire à 04 h, heure du serveur|Reiniciar si es necesario a las 04:00, hora del servidor' ;;
        caddy) value='Allow updates from existing Caddy stable repository|Mevcut Caddy kararlı deposu güncellemelerine izin ver|Updates aus bestehendem Caddy-Stable-Repository erlauben|Autoriser les mises à jour du dépôt stable Caddy existant|Permitir actualizaciones del repositorio estable de Caddy existente' ;;
        skip) value='Do not modify UFW|UFW ayarlarını değiştirme|UFW nicht ändern|Ne pas modifier UFW|No modificar UFW' ;;
        language) value='Select interface language|Arayüz dilini seç|Sprache auswählen|Choisir la langue|Seleccionar idioma' ;;
        help) value='Show help|Yardımı göster|Hilfe anzeigen|Afficher l’aide|Mostrar ayuda' ;;
        version) value='Print version|Sürümü göster|Version anzeigen|Afficher la version|Mostrar versión' ;;
        defaults) value='Default: SSH 22/TCP, HTTP 80/TCP, HTTPS 443/TCP, HTTP/3 443/UDP.|Varsayılan: SSH 22/TCP, HTTP 80/TCP, HTTPS 443/TCP, HTTP/3 443/UDP.|Standard: SSH 22/TCP, HTTP 80/TCP, HTTPS 443/TCP, HTTP/3 443/UDP.|Par défaut : SSH 22/TCP, HTTP 80/TCP, HTTPS 443/TCP, HTTP/3 443/UDP.|Predeterminado: SSH 22/TCP, HTTP 80/TCP, HTTPS 443/TCP, HTTP/3 443/UDP.' ;;
        backup) value='Backup existing configuration|Mevcut yapılandırmayı yedekle|Vorhandene Konfiguration sichern|Sauvegarder la configuration existante|Respaldar la configuración existente' ;;
        packages) value='Install required packages|Gerekli paketleri yükle|Benötigte Pakete installieren|Installer les paquets requis|Instalar los paquetes requeridos' ;;
        updates) value='Configure automatic Ubuntu updates|Otomatik Ubuntu güncellemelerini yapılandır|Automatische Ubuntu-Updates konfigurieren|Configurer les mises à jour automatiques Ubuntu|Configurar las actualizaciones automáticas de Ubuntu' ;;
        ssh) value='SSH configuration (keep existing authentication methods)|SSH yapılandırması (mevcut giriş yöntemlerini koru)|SSH-Konfiguration (Anmeldemethoden beibehalten)|Configuration SSH (conserver les méthodes d’authentification)|Configuración SSH (conservar los métodos de autenticación)' ;;
        ufw) value='UFW IPv4 + IPv6|UFW IPv4 + IPv6|UFW IPv4 + IPv6|UFW IPv4 + IPv6|UFW IPv4 + IPv6' ;;
        fail2ban) value='Fail2Ban SSH protection|Fail2Ban SSH koruması|Fail2Ban-SSH-Schutz|Protection SSH Fail2Ban|Protección SSH Fail2Ban' ;;
        maintenance) value='AppArmor and log maintenance|AppArmor ve günlük bakımı|AppArmor und Protokollpflege|AppArmor et entretien des journaux|AppArmor y mantenimiento de registros' ;;
        checks) value='Final checks|Son kontroller|Abschlussprüfungen|Vérifications finales|Comprobaciones finales' ;;
        complete) value='Completed. Verify a new SSH connection before closing this session.|Tamamlandı. Bu oturumu kapatmadan önce yeni bir SSH bağlantısını doğrulayın.|Abgeschlossen. Vor dem Schließen eine neue SSH-Verbindung prüfen.|Terminé. Vérifiez une nouvelle connexion SSH avant de fermer cette session.|Completado. Verifique una nueva conexión SSH antes de cerrar esta sesión.' ;;
        warn_done) value='Completed with warnings. Review output.|Uyarılarla tamamlandı. Çıktıyı inceleyin.|Mit Warnungen abgeschlossen. Ausgabe prüfen.|Terminé avec avertissements. Vérifiez la sortie.|Completado con advertencias. Revise la salida.' ;;
        *) value="$1" ;;
    esac
    local -a translations
    IFS="|" read -r -a translations <<< "$value"
    printf "%s" "${translations[$index]:-${translations[0]}}"
}
help_text() {
    printf 'Ubuntu Server Security v%s\n' "$VERSION"
    printf '%s: sudo env SSH_CONNECTION="$SSH_CONNECTION" bash ubuntu-server-security.sh [options]\n' "$(msg usage)"
    printf '  %-30s %s\n'         '--allow PORT/tcp|PORT/udp' "$(msg allow)"         '--auto-reboot' "$(msg reboot)"         '--caddy' "$(msg caddy)"         '--skip-firewall' "$(msg skip)"         '--lang en|tr|de|fr|es' "$(msg language)"         '--help' "$(msg help)"         '--version' "$(msg version)"
    printf '\n%s\n' "$(msg defaults)"
}

warn() { printf 'WARNING: %s\n' "$*" >&2; WARNINGS=$((WARNINGS + 1)); }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
step() { printf '\n== %s ==\n' "$*"; }
trap 'printf "\nERROR: line %s (exit %s). Config backup: %s\n" "$LINENO" "$?" "${BACKUP:-not created}" >&2' ERR

while (($#)); do
    case "$1" in
        --help|-h) SHOW_HELP=true; shift ;;
        --version) SHOW_VERSION=true; shift ;;
        --lang)
            (($# >= 2)) || die "--lang requires en, tr, de, fr or es"
            case "$2" in en|tr|de|fr|es) LANGUAGE="$2";; *) die "Unsupported language: $2";; esac
            shift 2 ;;
        --auto-reboot) AUTO_REBOOT=true; shift ;;
        --caddy) CADDY=true; shift ;;
        --skip-firewall) SKIP_UFW=true; shift ;;
        --allow)
            (($# >= 2)) || die "--allow requires PORT/tcp or PORT/udp"
            [[ "$2" =~ ^([0-9]{1,5})/(tcp|udp)$ ]] || die "Invalid port rule: $2"
            number=$((10#${BASH_REMATCH[1]}))
            protocol=${BASH_REMATCH[2]}
            ((number >= 1 && number <= 65535)) || die "Port out of range: $2"
            PORTS+=("$number/$protocol")
            shift 2 ;;
        *) die "Unknown option: $1" ;;
    esac
done

if $SHOW_HELP; then help_text; exit 0; fi
if $SHOW_VERSION; then echo "$VERSION"; exit 0; fi

[[ $EUID -eq 0 ]] || die "Run as root (sudo)."
[[ -r /etc/os-release ]] || die "Cannot identify Linux distribution."
# shellcheck disable=SC1091
source /etc/os-release
[[ "${ID:-}" == ubuntu ]] || die "Only Ubuntu is supported."
[[ "$(ps -p 1 -o comm=)" == systemd ]] || die "A systemd-based Ubuntu host is required."
[[ -z "${SSH_CONNECTION:-}" || "$(awk '{print $4}' <<< "$SSH_CONNECTION")" == 22 ]] ||
    die "Current SSH session is not on port 22. Migrate SSH safely before running."

if command -v sshd >/dev/null 2>&1; then
    ssh_config=$(sshd -T 2>/dev/null) || die "Existing SSH configuration is invalid."
    grep -qx 'port 22' <<< "$ssh_config" || die "SSH is not configured for port 22."
    if grep -E '^port ' <<< "$ssh_config" | grep -qvx 'port 22'; then
        die "Extra SSH ports are configured. Review them before using this script."
    fi
fi

step "$(msg backup)"
BACKUP=$(mktemp -d "/root/ubuntu-vds-backup-$(date +%Y%m%d-%H%M%S)-XXXXXX")
for path in /etc/apt/apt.conf.d /etc/ssh/sshd_config /etc/ssh/sshd_config.d \
    /etc/default/ufw /etc/ufw /etc/fail2ban /etc/systemd/journald.conf.d; do
    if [[ -e "$path" ]]; then cp -a --parents "$path" "$BACKUP/"; fi
done

step "$(msg packages)"
apt-get -o Acquire::Retries=3 update
NEEDRESTART_MODE=l apt-get -o DPkg::Lock::Timeout=120 install -y \
    openssh-server unattended-upgrades apt-listchanges ufw fail2ban \
    python3-systemd apparmor apparmor-utils needrestart logrotate ca-certificates

step "$(msg updates)"
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Enable "1";
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
APT_CONF=/etc/apt/apt.conf.d/99-zzzzzz-ubuntu-vds-maintenance
cat > "$APT_CONF" <<'EOF'
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}";
    "${distro_id}:${distro_codename}-security";
    "${distro_id}:${distro_codename}-updates";
};
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-New-Unused-Dependencies "false";
Unattended-Upgrade::Remove-Unused-Dependencies "false";
EOF
printf 'Unattended-Upgrade::Automatic-Reboot "%s";\n' "$AUTO_REBOOT" >> "$APT_CONF"
cat >> "$APT_CONF" <<'EOF'
Unattended-Upgrade::Automatic-Reboot-Time "04:00";
Unattended-Upgrade::Automatic-Reboot-WithUsers "false";
EOF
if $CADDY; then
    cat >> "$APT_CONF" <<'EOF'
Unattended-Upgrade::Origins-Pattern {
    "origin=cloudsmith/caddy/stable,archive=any-version,site=dl.cloudsmith.io";
};
EOF
fi
chmod 0644 /etc/apt/apt.conf.d/20auto-upgrades "$APT_CONF"
apt-config dump >/dev/null
systemctl enable --now unattended-upgrades.service
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer

step "$(msg ssh)"
mkdir -p /etc/ssh/sshd_config.d
SSH_FILE=/etc/ssh/sshd_config.d/00-ubuntu-vds-security.conf
cat > "$SSH_FILE" <<'EOF'
PermitEmptyPasswords no
PubkeyAuthentication yes
X11Forwarding no
LoginGraceTime 60
EOF
restore_ssh() {
    if [[ -f "$BACKUP$SSH_FILE" ]]; then
        cp -a "$BACKUP$SSH_FILE" "$SSH_FILE"
    else
        rm -f "$SSH_FILE"
    fi
}
if ! sshd -t; then
    restore_ssh
    die "New SSH configuration failed validation; restored previous file."
fi
if systemctl is-active --quiet ssh.service; then
    if ! systemctl reload ssh.service; then
        restore_ssh
        systemctl reload ssh.service || true
        die "SSH reload failed; restored previous file."
    fi
fi
for attempt in {1..10}; do
    if ss -H -lntp 'sport = :22' | grep -Eq '"sshd[^"]*"|"systemd"'; then break; fi
    sleep 1
done
if ! ss -H -lntp 'sport = :22' | grep -Eq '"sshd[^"]*"|"systemd"'; then
    die "SSH listener on TCP/22 was not confirmed. Firewall not modified."
fi

step "$(msg ufw)"
if $SKIP_UFW; then
    echo "UFW skipped by request."
elif systemctl is-active --quiet firewalld || systemctl is-active --quiet nftables; then
    warn "Another firewall service is active; UFW not modified."
elif ! ip6tables -L -n >/dev/null 2>&1; then
    warn "IPv6 netfilter unavailable; UFW not modified."
else
    allowed=$(printf '%s\n' "${PORTS[@]}")
    # Protect services on unexpected non-loopback listener ports, including VPNs.
    extra=$(ss -H -lntu | awk -v allowed="$allowed" '
        BEGIN { n=split(allowed,a,"\n"); for(i=1;i<=n;i++) ok[a[i]]=1 }
        {
            addr=$5; port=addr; sub(/^.*:/,"",port)
            if (addr ~ /^127\./ || addr ~ /^\[::1\]:/) next
            if (ok[port "/" $1]) next
            if ($1=="udp" && (port==68 || port==546)) next
            print $1,addr
        }')
    if [[ -n "$extra" ]]; then
        warn "Unexpected listening ports; UFW not modified. Review and use --allow if needed."
        printf '%s\n' "$extra"
    else
        active=false
        if ufw status | grep -q '^Status: active'; then active=true; fi
        if grep -q '^IPV6=' /etc/default/ufw; then
            sed -i 's/^IPV6=.*/IPV6=yes/' /etc/default/ufw
        else
            printf '\nIPV6=yes\n' >> /etc/default/ufw
        fi
        if ! $active; then
            ufw default deny incoming
            ufw default allow outgoing
        else
            echo "Existing active UFW default policies preserved."
        fi
        for rule in "${PORTS[@]}"; do ufw allow "$rule"; done
        ufw logging low
        if $active; then ufw reload; else ufw --force enable; fi
        ufw status verbose
        if ! ufw status | grep -q '22/tcp (v6)'; then
            warn "IPv6 SSH rule not confirmed in UFW output; inspect existing rules."
        fi
    fi
fi

step "$(msg fail2ban)"
mkdir -p /etc/fail2ban/jail.d
cat > /etc/fail2ban/jail.d/99-zz-ubuntu-vds-sshd.local <<'EOF'
[sshd]
enabled = true
port = 22
backend = systemd
maxretry = 5
findtime = 10m
bantime = 1h
bantime.increment = true
bantime.maxtime = 7d
EOF
if fail2ban-client -t; then
    systemctl enable fail2ban.service
    if systemctl restart fail2ban.service; then
        for attempt in {1..20}; do
            if fail2ban-client ping >/dev/null 2>&1; then break; fi
            sleep 1
        done
        if ! fail2ban-client status sshd; then
            warn "Fail2Ban sshd jail not confirmed."
            journalctl -u fail2ban.service -n 30 --no-pager || true
        fi
    else
        warn "Fail2Ban service restart failed."
        journalctl -u fail2ban.service -n 30 --no-pager || true
    fi
else
    warn "Fail2Ban configuration test failed; service not restarted."
fi

step "$(msg maintenance)"
systemctl enable --now apparmor.service || warn "AppArmor service unavailable."
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-ubuntu-vds-maintenance.conf <<'EOF'
[Journal]
SystemMaxUse=500M
SystemKeepFree=1G
MaxRetentionSec=30day
Compress=yes
EOF
systemctl restart systemd-journald.service
systemctl enable --now logrotate.timer
if lsblk -b -n -o DISC-MAX | awk '$1+0>0 {f=1} END {exit !f}'; then
    systemctl enable --now fstrim.timer || warn "TRIM timer unavailable."
else
    echo "Discard/TRIM support not detected; timer left unchanged."
fi

step "$(msg checks)"
if ! unattended-upgrade --dry-run; then
    warn "Unattended-upgrade simulation failed; review APT logs or retry after active package jobs finish."
fi
systemctl list-timers --all --no-pager apt-daily.timer apt-daily-upgrade.timer logrotate.timer fstrim.timer
apt-config dump | grep -E 'APT::Periodic::|Unattended-Upgrade::Automatic-Reboot' || true
ufw status verbose || true
fail2ban-client status sshd || true
aa-status || true
ss -tulnp
df -h
free -h
systemctl --failed --no-pager
if command -v docker >/dev/null 2>&1; then
    docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' || true
    echo "NOTICE: Docker published ports may bypass UFW. Review container port bindings."
fi
if [[ -f /var/run/reboot-required ]]; then echo "NOTICE: A reboot is required."; fi
echo "Automatic reboot: $AUTO_REBOOT (server local time 04:00 when enabled)."
echo "Backup: $BACKUP"
if ((WARNINGS > 0)); then
    echo "$(msg warn_done) ($WARNINGS)"
    exit 2
fi
echo "$(msg complete)"
