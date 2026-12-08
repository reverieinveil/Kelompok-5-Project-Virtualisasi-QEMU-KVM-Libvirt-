#!/usr/bin/env bash
# Pemeriksaan konfigurasi domain Guest dari sisi Ubuntu Host.
set -euo pipefail
VM_NAME="${1:-ubuntu-guest}"

printf '== Status VM %s ==\n' "$VM_NAME"
sudo virsh list --all
sudo virsh dominfo "$VM_NAME"

printf '\n%s\n' '== Jumlah vCPU =='
sudo virsh vcpucount "$VM_NAME"

printf '\n%s\n' '== Perangkat disk dan CD-ROM =='
sudo virsh domblklist "$VM_NAME" --details

printf '\n%s\n' '== Informasi disk QCOW2 =='
sudo qemu-img info "/var/lib/libvirt/images/${VM_NAME}.qcow2"

printf '\n%s\n' '== Perangkat jaringan =='
sudo virsh domiflist "$VM_NAME"

printf '\n%s\n' '== Tipe domain pada XML Libvirt =='
sudo virsh dumpxml "$VM_NAME" | grep -F '<domain type' || true

printf '\n%s\n' 'Catatan: virsh dommemstat hanya memberikan statistik aktif ketika VM sedang berjalan.'
