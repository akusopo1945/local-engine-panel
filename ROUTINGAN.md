# 🌐 Panduan Routing & Automasi Server (v3.7.1)

Dokumen ini menjelaskan infrastruktur routing dinamis dan sistem automasi yang berjalan di VPS ini.

---

## 🏗️ Hirarki & Jalur Akses

Server ini mendukung dua jalur routing yang dapat dipantau melalui **Local Engine Panel**.

### 1. Worker Hierarchy (Cloudflare Path)
*   **Domain Publik**: `*.akuncilik.workers.dev`
*   **Domain Internal**: `project.20.205.121.102.nip.io`
*   **Karakteristik**: Trafik disaring oleh Cloudflare Workers, menyembunyikan IP VPS asli.

### 2. Direct Hierarchy (DuckDNS Path)
*   **Domain**: `project.duckdns.org`
*   **Karakteristik**: Trafik langsung menuju VPS. Digunakan untuk origin utama dan integrasi SSL DuckDNS.

---

## 🛠️ Sistem Automasi (Local Engine)

Pengelolaan project dilakukan melalui panel web atau script automasi.

### 📍 Lokasi Komponen
*   **Panel Web**: `/var/www/html/local-panel`
*   **Script Utama**: `/home/akuncilik/.gemini/tmp/sites-available/setup-project.sh`
*   **Sudoers Config**: `/etc/sudoers.d/local-panel-automator`

### 🔒 Fitur Proteksi (LOCKED Nodes)
Node infrastruktur inti seperti `local-panel` ditandai sebagai **PROTECTED** di dalam sistem. Node ini bersifat **Read-Only** di dashboard untuk mencegah kesalahan konfigurasi yang dapat memutus akses admin.

---

## ⚙️ Cara Menambah/Update Project

1.  Buka dashboard di browser (IP/local-panel/).
2.  Gunakan tab **[ DEPLOY_NEW ]**.
3.  Masukkan Nama Project, Subdomain DuckDNS, dan Token.
4.  Centang **SSL** jika ingin mengaktifkan HTTPS otomatis via Certbot.
5.  Tekan **[ INITIALIZE_NODE ]**.

---

## 💡 Troubleshooting Cepat
*   **Error 502**: Project backend (seperti Next.js) belum dijalankan. Cek status `pm2 list`.
*   **SSL Failed**: Pastikan port 80 terbuka dan DNS sudah tersinkronisasi sempurna ke IP VPS.
*   **Protected Node Error**: Perubahan pada node `LOCKED` harus dilakukan manual via SSH.

---
*Terakhir diperbarui: Senin, 13 April 2026 // v3.7.1*
