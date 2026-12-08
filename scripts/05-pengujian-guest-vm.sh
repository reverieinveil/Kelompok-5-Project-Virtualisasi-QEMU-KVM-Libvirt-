#!/usr/bin/env bash
# Menu pengujian berdasarkan bagian 3.7 pada laporan.
# Jalankan SCRIPT INI DI DALAM Ubuntu Guest, bukan pada Host.
set -euo pipefail

if [[ "$(hostname)" != 'ubuntu-guest' ]]; then
  echo 'Peringatan: hostname saat ini bukan ubuntu-guest.'
  read -r -p 'Tetap lanjutkan? Ketik YA untuk memastikan: ' CONFIRM
  [[ "$CONFIRM" == 'YA' ]] || exit 1
fi

show_menu() {
  cat <<'MENU'
Pilih pengujian Guest VM:
  1) Penggunaan CPU (stress-ng, 2 worker, 60 detik)
  2) Penggunaan memori (stress-ng, 128 MB, 30 detik)
  3) Operasi disk (tulis/baca berkas uji 512 MiB, lalu hapus)
  4) Konektivitas jaringan (ip a dan ping)
  5) Waktu startup (systemd-analyze time)
  6) Stabilitas (CPU + memori, rencana 120 detik)
  7) Pemeriksaan setelah uji (uptime, free, journalctl)
  0) Keluar
MENU
}

need_stress_ng() {
  if ! command -v stress-ng >/dev/null 2>&1; then
    echo 'stress-ng belum terpasang. Laporan mencatat versi 0.20.01.'
    echo 'Pasang sesuai kebutuhan dengan: sudo apt update && sudo apt install stress-ng'
    exit 1
  fi
}

while true; do
  printf '\n'
  show_menu
  read -r -p 'Pilihan: ' choice
  case "$choice" in
    1)
      need_stress_ng
      echo 'Uji CPU akan memberi beban pada 2 worker selama 60 detik.'
      read -r -p 'Lanjutkan? Ketik YA: ' confirm
      [[ "$confirm" == 'YA' ]] || continue
      stress-ng --cpu 2 --timeout 60s --metrics-brief
      ;;
    2)
      need_stress_ng
      echo 'Memori Guest saat ini:'
      free -m
      echo 'Untuk pemantauan berkala di terminal lain, gunakan: watch -n 1 free -m'
      read -r -p 'Lanjutkan stress-ng 128 MB selama 30 detik? Ketik YA: ' confirm
      [[ "$confirm" == 'YA' ]] || continue
      stress-ng --vm 1 --vm-bytes 128M --timeout 30s --metrics-brief
      free -m
      ;;
    3)
      echo 'Uji disk menulis berkas sementara sebesar 512 MiB pada direktori saat ini.'
      echo 'Pastikan ruang kosong mencukupi dan tidak ada file tes.img yang perlu disimpan.'
      [[ ! -e tes.img ]] || { echo 'tes.img sudah ada; tidak akan ditimpa.'; continue; }
      read -r -p 'Lanjutkan? Ketik YA: ' confirm
      [[ "$confirm" == 'YA' ]] || continue
      cleanup() { rm -f tes.img; }
      trap cleanup EXIT
      lsblk
      df -h
      dd if=/dev/zero of=tes.img bs=1M count=512 oflag=direct status=progress
      dd if=tes.img of=/dev/null bs=1M status=progress
      rm -f tes.img
      trap - EXIT
      ;;
    4)
      ip a
      ping -c 4 8.8.8.8
      ping -c 4 google.com
      ;;
    5)
      systemd-analyze time
      ;;
    6)
      need_stress_ng
      echo 'PERHATIAN: Host proyek hanya memiliki sekitar 1,9 GiB RAM, sedangkan alokasi maksimum Guest adalah 2048 MiB.'
      echo 'Pengujian gabungan dapat membuat Host melambat. Laporan mencatat uji aktual dihentikan setelah 58,50 detik, bukan 120 detik.'
      read -r -p 'Jalankan uji hingga 120 detik? Ketik YA: ' confirm
      [[ "$confirm" == 'YA' ]] || continue
      stress-ng --cpu 1 --vm 1 --vm-bytes 128M --timeout 120s --metrics-brief
      ;;
    7)
      uptime
      free -m
      journalctl -p err -b --no-pager | tail -n 20
      ;;
    0) exit 0 ;;
    *) echo 'Pilihan tidak dikenal.' ;;
  esac
done
