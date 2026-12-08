#!/usr/bin/env bash
# Dokumentasi susunan ulang perintah instalasi dari laporan Kelompok 5.
# Jalankan dari Ubuntu Host 24.04 menggunakan akun biasa yang memiliki sudo.
set -euo pipefail

printf '%s\n' '== Pembaruan daftar paket =='
sudo apt update

printf '%s\n' '== Instalasi QEMU/KVM, Libvirt, dan cpu-checker =='
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients cpu-checker

printf '%s\n' '== Instalasi virtinst dan virt-viewer =='
sudo apt install -y virtinst virt-viewer

printf '%s\n' '== Instalasi virt-manager =='
sudo apt install -y virt-manager

printf '\n%s\n' 'Instalasi paket selesai.'
printf '%s\n' 'Langkah keanggotaan grup dicatat terpisah pada 02-verifikasi-host.sh.'
