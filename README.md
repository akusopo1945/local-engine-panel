# 🚀 LOCAL PANEL ENGINE // v3.8.0

Sistem manajemen infrastruktur otomatis untuk mengelola project web di VPS menggunakan Nginx, DuckDNS, dan SSL Certbot.

## 📂 Struktur Direktori
```text
/var/www/html/local-panel/
├── index.html        # Dashboard Frontend (React/Tailwind)
├── api.php           # Backend API (PHP)
├── README.md         # Dokumentasi & Tutorial ini
├── bin/
│   └── setup-project.sh  # Core Automation Script
└── logs/             # (Auto-generated) Log aktivitas deployment
```

## ⚙️ Cara Install / Pindah Server
Jika Anda memindahkan folder ini ke server baru, lakukan langkah berikut:

1.  **Izin Eksekusi**:
    ```bash
    sudo chmod +x /var/www/html/local-panel/bin/setup-project.sh
    sudo chown -R www-data:www-data /var/www/html/local-panel/
    ```

2.  **Sudoers Bypass (PENTING)**:
    Agar panel bisa membuat project tanpa input password root, buat file sudoers:
    ```bash
    echo "www-data ALL=(ALL) NOPASSWD: /var/www/html/local-panel/bin/setup-project.sh" | sudo tee /etc/sudoers.d/local-panel-automator
    ```

3.  **Certbot**: Pastikan `certbot` dan `python3-certbot-nginx` terinstall jika ingin menggunakan fitur SSL.

## 🚀 Penggunaan
1.  Buka `http://<IP-VPS>/local-panel/` di browser.
2.  Gunakan tab **[ DEPLOY_NEW ]** untuk inisialisasi project baru.
3.  Pantau status routing di tab **[ TOPOLOGY ]**.

## 🛡️ Keamanan (Protected Nodes)
Node `local-panel` terproteksi secara hardcoded di `api.php` dan `index.html`. Modifikasi melalui web panel dinonaktifkan untuk menjaga stabilitas sistem.

---
*Created by AKUNCILIK_LABS // April 2026*
