#!/usr/bin/env bash
# Contoh pembuatan Guest VM sesuai parameter pada laporan.
# Jalankan dari Ubuntu Host sebagai pengguna biasa yang memiliki sudo.
set -euo pipefail

VM_NAME="ubuntu-guest"
DISK_PATH="/var/lib/libvirt/images/${VM_NAME}.qcow2"
ISO_NAME="ubuntu-26.04.1-live-server-amd64.iso"

# Ambil home pengguna asli bila script dipanggil melalui sudo.
CALLING_USER="${SUDO_USER:-$USER}"
CALLING_HOME="$(getent passwd "$CALLING_USER" | cut -d: -f6)"
if [[ -z "$CALLING_HOME" ]]; then
  CALLING_HOME="$HOME"
fi
ISO_PATH="${ISO_PATH:-${CALLING_HOME}/Downloads/${ISO_NAME}}"

printf 'Nama Guest VM : %s\n' "$VM_NAME"
printf 'Lokasi ISO    : %s\n' "$ISO_PATH"
printf 'Lokasi disk   : %s\n' "$DISK_PATH"

if [[ ! -f "$ISO_PATH" ]]; then
  echo "ISO tidak ditemukan: $ISO_PATH" >&2
  echo 'Letakkan ISO di Downloads, atau jalankan dengan ISO_PATH=/jalur/file.iso.' >&2
  exit 1
fi

if sudo virsh -c qemu:///system dominfo "$VM_NAME" >/dev/null 2>&1; then
  echo "Domain '$VM_NAME' sudah terdaftar. Script dihentikan agar VM tidak dibuat dua kali." >&2
  echo 'Untuk VM yang sudah ada, gunakan 04-pemeriksaan-guest-vm.sh atau 07-ekspor-xml-aktual.sh.' >&2
  exit 1
fi

if sudo test -e "$DISK_PATH"; then
  echo "Berkas disk sudah ada: $DISK_PATH. Periksa sebelum melanjutkan." >&2
  exit 1
fi

printf '\n%s\n' '== Status jaringan default =='
sudo virsh net-list --all
if ! sudo virsh net-info default >/dev/null 2>&1; then
  echo 'Jaringan Libvirt bernama default tidak ditemukan. Periksa konfigurasi jaringan terlebih dahulu.' >&2
  exit 1
fi

printf '\n%s\n' '== Ruang kosong pada lokasi penyimpanan VM =='
df -h /var/lib/libvirt/images
printf '%s\n' 'Pastikan ruang penyimpanan mencukupi sebelum membuat disk virtual 20 GiB.'

read -r -p 'Lanjutkan pembuatan VM baru ubuntu-guest? Ketik YA untuk melanjutkan: ' CONFIRM
if [[ "$CONFIRM" != 'YA' ]]; then
  echo 'Dibatalkan oleh pengguna.'
  exit 0
fi

sudo virt-install \
  --connect qemu:///system \
  --name "$VM_NAME" \
  --virt-type kvm \
  --memory 2048 --vcpus 2 \
  --disk "path=${DISK_PATH},size=20,format=qcow2,bus=virtio" \
  --cdrom "$ISO_PATH" \
  --network network=default,model=virtio \
  --graphics spice --noautoconsole \
  --osinfo detect=on,require=off

printf '\n%s\n' 'Perintah virt-install telah dipanggil.'
printf '%s\n' 'Lanjutkan instalasi sistem operasi melalui virt-viewer atau virt-manager.'
