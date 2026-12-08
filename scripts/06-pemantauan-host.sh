#!/usr/bin/env bash
# Pemantauan proses QEMU dan sysbench pada Ubuntu Host.
set -euo pipefail

printf '%s\n' '== Proses QEMU yang berjalan =='
pgrep -af qemu-system-x86_64 || true

mapfile -t PIDS < <(pgrep -f '[q]emu-system-x86_64' || true)
if ((${#PIDS[@]} > 0)); then
  printf '\nPID yang ditemukan: %s\n' "${PIDS[*]}"
  read -r -p 'Masukkan PID QEMU yang ingin dipantau (Enter untuk lewati): ' PID
  if [[ -n "$PID" ]]; then
    if [[ "$PID" =~ ^[0-9]+$ ]] && ps -p "$PID" >/dev/null 2>&1; then
      top -p "$PID"
    else
      echo 'PID tidak valid atau proses sudah tidak berjalan.'
    fi
  fi
fi

printf '\n%s\n' '== Sysbench CPU pada Host =='
echo 'Catatan: laporan hanya memiliki hasil sysbench dari Host, bukan dari Guest.'
if command -v sysbench >/dev/null 2>&1; then
  read -r -p 'Jalankan sysbench CPU 30 detik pada Host? Ketik YA: ' CONFIRM
  if [[ "$CONFIRM" == 'YA' ]]; then
    sysbench --threads=2 --cpu-max-prime=20000 --time=30 cpu run
  fi
else
  echo 'sysbench belum tersedia. Laporan mencatat versi 1.0.20.'
  echo 'Pasang sesuai kebutuhan dengan: sudo apt install sysbench'
fi
