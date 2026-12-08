#!/usr/bin/env bash
# Pemeriksaan dukungan nested virtualization dan instalasi QEMU/KVM/Libvirt.
set -u

printf '\n%s\n' '== Flag virtualisasi CPU (amd64 AMD: svm; Intel: vmx) =='
grep -E -o 'vmx|svm' /proc/cpuinfo | sort -u || true

printf '\n%s\n' '== Pemeriksaan kvm-ok =='
if command -v kvm-ok >/dev/null 2>&1; then
  sudo kvm-ok
else
  echo 'kvm-ok belum tersedia. Pastikan paket cpu-checker terpasang.'
fi

printf '\n%s\n' '== Izin perangkat /dev/kvm =='
ls -l /dev/kvm 2>/dev/null || echo '/dev/kvm tidak ditemukan.'

printf '\n%s\n' '== Versi QEMU =='
qemu-system-x86_64 --version || true

printf '\n%s\n' '== Versi Libvirt dan URI koneksi =='
sudo virsh --version || true
sudo virsh uri || true

printf '\n%s\n' '== Keanggotaan grup pengguna =='
groups

printf '\n%s\n' 'Bila grup libvirt belum tercantum, jalankan perintah berikut satu kali:'
printf '%s\n' 'sudo usermod -aG libvirt "$USER"'
printf '%s\n' 'Setelah itu, logout lalu login kembali agar keanggotaan grup diterapkan.'

printf '\n%s\n' '== Daftar jaringan virtual Libvirt =='
sudo virsh net-list --all || true
