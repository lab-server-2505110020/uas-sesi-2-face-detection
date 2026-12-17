# Urutan menjalankan (NIM 2505110020)

## 0. Masukkan file ke repo (di laptop)
Ekstrak zip ke dalam folder fork-mu, lalu:

    git checkout -b infra
    git add .
    git status          # pastikan tidak ada .env, certs/, auth/
    git commit -m "Tambah infrastruktur UAS"
    git push -u origin infra

Buka Pull Request di GitHub (base: fork-mu, bukan repo asal), lalu merge.

## 1. Azure (VM Ubuntu, NSG hanya 22/80/443, DNS label diisi)
Pasang Docker dan Tailscale:

    curl -fsSL https://get.docker.com | sudo sh
    sudo usermod -aG docker $USER     # lalu logout dan login lagi
    curl -fsSL https://tailscale.com/install.sh | sh
    sudo tailscale up                 # akun yang SAMA dengan Jetson
    tailscale ip -4                   # catat IP Azure

    git clone <URL-REPO> uas && cd uas
    sudo sh scripts/azure-setup.sh <domain-azure>
    cp .env.example .env
    openssl rand -hex 32              # tempel ke EDGE_TOKEN
    nano .env && chmod 600 .env

## 2. Jetson (login sebagai uas-2505110020)

    git clone <URL-REPO> uas && cd uas
    cp .env.example .env
    nano .env && chmod 600 .env       # EDGE_TOKEN sama persis dengan Azure
    docker compose -f docker-compose.jetson.yml up -d --build
    sudo sh scripts/install-watchdog.sh
    docker compose -f docker-compose.jetson.yml ps

## 3. Jalankan gateway (Azure)

    docker compose -f docker-compose.azure.yml up -d --build
    docker compose -f docker-compose.azure.yml ps

Buka https://<domain-azure>, terima peringatan sertifikat, unggah foto.

## 4. Firewall dan SSH (setelah aplikasi jalan)

    # Jetson
    sudo sh scripts/jetson-firewall.sh <IP_TAILSCALE_AZURE>
    sudo sh scripts/ssh-hardening.sh 99-uas.conf
    # Azure
    sudo sh scripts/ssh-hardening.sh 00-uas.conf

Tes login di jendela baru sebelum menutup sesi lama.

## 5. Pengujian (D=domain Azure)

    curl -I http://D                                  # 301 + X-UAS-Group
    curl -m 5 http://100.104.7.112/health             # dari Azure: 200; dari laptop: timeout
    curl -i http://100.104.7.112/api/logs             # dari Azure: 401
    for i in $(seq 15); do curl -sk -o /dev/null -w '%{http_code} ' https://D/; done   # ada 429
    curl -sk -o /dev/null -w '%{http_code}\n' https://D/admin            # 401
    curl -sk -u admin -o /dev/null -w '%{http_code}\n' https://D/admin   # 200
    # ulangi dua baris terakhir untuk /api/logs/export dan /api/logs/clear (-X POST)
    docker exec edge-ai-1 id && docker exec edge-ai-2 id && docker exec edge-lb id   # bukan uid 0
    docker exec gateway id && docker exec dashboard id                              # di Azure
    docker kill edge-ai-1                             # Jetson, sambil unggah foto
    sudo reboot                                       # lalu cek riwayat masih ada

Lakukan /api/logs/clear PALING AKHIR karena menghapus riwayat.

Benchmark: `sudo nvpmodel -q`, `sudo tegrastats`, lalu `sudo nvpmodel -m 0` (MAXN).

## 6. Penutup
Deallocate VM Azure dari portal.
