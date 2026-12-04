# Ubuntu Server Security — Seguridad de servidores Ubuntu

[English](../README.md) | [Türkçe](README.tr.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | Español

Script Bash de código abierto para reforzar la seguridad y automatizar el mantenimiento de servidores Ubuntu VPS, VDS y cloud.

## Funciones

- Actualizaciones diarias de seguridad y paquetes estables desde los repositorios oficiales de Ubuntu; limpieza semanal de la caché APT y de núcleos sin utilizar.
- SSH en TCP 22, sin cambiar las políticas existentes de acceso root o mediante contraseña.
- Cortafuegos UFW IPv4 e IPv6: 22/TCP, 80/TCP, 443/TCP y 443/UDP (HTTP/3).
- Fail2Ban: cinco intentos SSH fallidos en diez minutos; bloqueo inicial de una hora y duración incremental de hasta siete días en versiones compatibles.
- AppArmor, logrotate, retención de registros de 30 días y límite persistente de 500 MiB; TRIM semanal si está disponible.
- Copia de configuración e informe final del estado del sistema.

## Instalación

Se requiere una versión compatible de Ubuntu con systemd (por ejemplo, 22.04, 24.04 o 26.04 LTS), acceso root/sudo y repositorios APT funcionales. El SSH existente debe utilizar el puerto 22. Se instala OpenSSH si falta, pero no se migran automáticamente los puertos personalizados. Cree una instantánea y verifique el acceso a la consola de recuperación.

```bash
git clone https://github.com/hidirgungor/ubuntu-server-security.git
cd ubuntu-server-security
less ubuntu-server-security.sh
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --lang es
```

| Opción | Descripción |
| --- | --- |
| --lang en/tr/de/fr/es | Idioma de ayuda y mensajes de progreso |
| --allow PORT/tcp o PORT/udp | Permitir un puerto adicional (repetible) |
| --auto-reboot | Reiniciar si es necesario a las 04:00, hora local del servidor |
| --caddy | Actualizaciones del repositorio estable oficial de Caddy ya configurado |
| --skip-firewall | No modificar UFW |
| --help / --version | Ayuda / versión |

El reinicio automático está desactivado por defecto. Las salidas del sistema y algunos avisos técnicos permanecen en inglés.

## Seguridad y verificación

Se conservan las reglas y políticas UFW activas. Si hay puertos inesperados, otro cortafuegos activo o falta netfilter IPv6, se omiten los cambios en UFW. --allow abre puertos a todas las fuentes IPv4 e IPv6. Los puertos publicados por Docker pueden eludir UFW; revise también el cortafuegos del proveedor.

```bash
sudo ufw status verbose
sudo fail2ban-client status sshd
systemctl list-timers --all apt-daily.timer apt-daily-upgrade.timer
sudo unattended-upgrade --dry-run --debug
sudo systemctl --failed
```

Código de salida 0: sin avisos notificados; 2: con avisos; otros valores distintos de cero: error. Compruebe una segunda sesión SSH antes de cerrar la actual. Las actualizaciones pueden reiniciar servicios. No hay actualización automática de la versión principal de Ubuntu ni imágenes Docker, ni cambios de base de datos. Copias de configuración en /root/ubuntu-vds-backup-*; no sustituyen una copia completa.

Las pruebas de integración de todas las versiones mencionadas aún están pendientes. Pruebe primero en una máquina virtual de ensayo. [Plan de pruebas](TESTING.md) · [Política de seguridad](../SECURITY.md) · [Licencia MIT](../LICENSE).

Proyecto independiente, no afiliado a Canonical ni Ubuntu.
