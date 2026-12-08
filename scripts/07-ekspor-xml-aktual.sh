#!/usr/bin/env bash
# Ekspor konfigurasi aktual domain dari Libvirt ke folder konfigurasi repository.
set -euo pipefail
VM_NAME="${1:-ubuntu-guest}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${SCRIPT_DIR}/../konfigurasi"
OUTPUT_FILE="${OUTPUT_DIR}/${VM_NAME}-aktual.xml"
mkdir -p "$OUTPUT_DIR"

if ! sudo virsh -c qemu:///system dominfo "$VM_NAME" >/dev/null 2>&1; then
  echo "VM '$VM_NAME' tidak ditemukan pada koneksi qemu:///system." >&2
  exit 1
fi

sudo virsh -c qemu:///system dumpxml "$VM_NAME" > "$OUTPUT_FILE"
echo "XML aktual berhasil diekspor ke: $OUTPUT_FILE"
echo 'Periksa kembali file tersebut sebelum dipublikasikan; hapus nilai identitas atau path lokal yang tidak ingin dibagikan.'
