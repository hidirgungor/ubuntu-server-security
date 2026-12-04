# Ubuntu Server Security — Ubuntu Sunucu Güvenliği

[English](../README.md) | Türkçe | [Deutsch](README.de.md) | [Français](README.fr.md) | [Español](README.es.md)

Ubuntu VPS, VDS ve bulut sunucuları için açık kaynaklı Bash güvenlik ve otomatik bakım scripti. Ubuntu güvenlik güncellemeleri, IPv4/IPv6 UFW güvenlik duvarı, SSH koruması, Fail2Ban, AppArmor, sistem günlükleri ve disk bakımı tek kurulumda yapılandırılır.

## Özellikler

- Resmi Ubuntu depolarından günlük güvenlik ve kararlı paket güncellemeleri, haftalık APT önbellek temizliği ve kullanılmayan çekirdeklerin temizlenmesi.
- SSH 22/TCP kontrolü, mevcut root ve şifreli giriş politikalarını değiştirmeden temel güvenlik ayarları.
- IPv4 ve IPv6 için 22/TCP, 80/TCP, 443/TCP ve 443/UDP (HTTP/3) kuralları.
- Fail2Ban: 10 dakikada 5 başarısız SSH girişinden sonra başlangıçta 1 saat engelleme; uyumlu sürümlerde artan süre en fazla 7 gün.
- AppArmor, logrotate, 30 günlük sistem günlüğü saklama hedefi ve 500 MiB kalıcı günlük sınırı; desteklenirse haftalık TRIM.
- Ayar yedekleri ve kurulum sonrası sistem raporu.

## Kurulum

Systemd kullanan, desteklenen bir Ubuntu sürümü (örneğin 22.04, 24.04 veya 26.04 LTS), root/sudo yetkisi ve çalışan APT depoları gerekir. Mevcut SSH hizmeti 22 numaralı portta olmalıdır. SSH kurulu değilse yüklenir; farklı bir SSH portu otomatik taşınmaz. Önce VDS panelinden snapshot alın ve kurtarma konsolu erişiminizi doğrulayın.

```bash
git clone https://github.com/hidirgungor/ubuntu-server-security.git
cd ubuntu-server-security
less ubuntu-server-security.sh
sudo env SSH_CONNECTION="${SSH_CONNECTION:-}" bash ubuntu-server-security.sh --lang tr
```

| Seçenek | Açıklama |
| --- | --- |
| --lang en/tr/de/fr/es | Yardım ve ana ilerleme mesajlarının dili |
| --allow PORT/tcp veya PORT/udp | Ek port açma; birden fazla kullanılabilir |
| --auto-reboot | Gerektiğinde sunucu yerel saatine göre 04.00'te otomatik yeniden başlatma |
| --caddy | Mevcut resmi Caddy kararlı APT deposu için otomatik güncelleme |
| --skip-firewall | UFW ayarlarına dokunmama |
| --help / --version | Yardım / sürüm bilgisi |

Ana dil İngilizcedir. Sistem komutları, teknik çıktılar ve bazı uyarılar İngilizce kalır. Varsayılan olarak sunucu otomatik yeniden başlatılmaz.

## Güvenlik ve doğrulama

Mevcut aktif UFW kuralları ve varsayılan politikaları korunur. Beklenmeyen dinleme portları, başka bir aktif güvenlik duvarı veya IPv6 netfilter eksikliği varsa UFW değişiklikleri atlanır. --allow yalnızca kasıtlı olarak herkese açılacak servisler için kullanılmalıdır. Docker portları UFW'yi atlayabilir; sunucu sağlayıcısının güvenlik duvarı ve Docker port eşlemesi ayrıca kontrol edilmelidir.

```bash
sudo ufw status verbose
sudo fail2ban-client status sshd
systemctl list-timers --all apt-daily.timer apt-daily-upgrade.timer
sudo unattended-upgrade --dry-run --debug
sudo systemctl --failed
```

Çıkış kodu 0: uyarısız tamamlandı; 2: uyarıyla tamamlandı; diğer sıfır dışı değer: hata. Mevcut SSH oturumunu kapatmadan yeni oturum açarak doğrulayın. Paket güncellemeleri servisleri yeniden başlatabilir. Docker imajları, veritabanları ve ana Ubuntu sürümü otomatik yükseltilmez. Ayar yedeği /root/ubuntu-vds-backup-* altındadır; tam sistem yedeği değildir.

Belirtilen tüm sürümlerde canlı entegrasyon testi henüz yapılmamıştır. Önce test VM üzerinde deneyin. [Test planı](TESTING.md) · [Güvenlik politikası](../SECURITY.md) · [MIT lisansı](../LICENSE).

Canonical veya Ubuntu tarafından resmi olarak desteklenen bir proje değildir.
