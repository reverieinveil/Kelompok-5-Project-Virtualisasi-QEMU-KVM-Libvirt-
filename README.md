# Proyek Virtualisasi QEMU/KVM dan Libvirt - Kelompok 5

Repository ini berisi dokumentasi teknis proyek **Hypervisor Mini**, yaitu pembangunan lingkungan virtualisasi bertingkat (*nested virtualization*) menggunakan QEMU/KVM dan Libvirt pada Ubuntu Server 24.04 LTS yang berjalan di VirtualBox.

> **Catatan penting tentang isi repository**
>
> File script (`.sh`) dan XML di repository ini disusun sebagai dokumentasi berdasarkan perintah, spesifikasi, dan hasil yang tercatat di laporan proyek. Kelompok menjalankan perintah secara langsung melalui Terminal dan mendokumentasikannya dengan screenshot; laporan tidak menyatakan bahwa seluruh perintah tersebut sebelumnya dijalankan sebagai file script terpisah. Karena itu, file script di sini adalah susunan ulang untuk dokumentasi dan penggunaan ulang, bukan bukti bahwa script pernah dijalankan saat praktikum.
>
> File `konfigurasi/ubuntu-guest.xml` merupakan contoh konfigurasi ringkas berdasarkan spesifikasi pada laporan, bukan salinan lengkap hasil ekspor XML dari mesin yang sedang berjalan. Untuk XML yang benar-benar sesuai dengan VM pada perangkat, gunakan script ekspor yang disediakan.

## 1. Tujuan Proyek

Membangun dan memverifikasi lingkungan virtualisasi sederhana dengan QEMU/KVM dan Libvirt, membuat satu Guest VM Ubuntu Server, memeriksa alokasi sumber daya, serta melakukan pengujian dasar CPU, memori, penyimpanan, jaringan, waktu startup, dan stabilitas.

## 2. Arsitektur Lingkungan

```text
Komputer Fisik
└── VirtualBox 7.2.16
    └── Ubuntu Server 24.04 LTS (Host proyek)
        ├── QEMU 8.2.2
        ├── KVM (modul kernel Linux)
        ├── Libvirt 10.0.0
        └── Guest VM: ubuntu-guest
            └── Ubuntu Server 26.04.1 LTS (AMD64)
```

VirtualBox menjadi lapisan virtualisasi pertama. Ubuntu Server 24.04 LTS di dalam VirtualBox berperan sebagai Host proyek. QEMU menyediakan perangkat keras virtual, KVM menyediakan akselerasi virtualisasi melalui kernel Linux, sedangkan Libvirt digunakan untuk mengelola Guest VM.

## 3. Spesifikasi yang Dicatat

### Host proyek

| Komponen | Spesifikasi |
|---|---|
| Komputer fisik | AMD Ryzen 5 3500U with Radeon Vega Mobile Gfx |
| Hypervisor lapisan pertama | VirtualBox 7.2.16 |
| Sistem operasi Host proyek | Ubuntu 24.04 LTS (Noble) |
| CPU pada Host proyek | 2 core |
| Memori pada Host proyek | Sekitar 1,9 GiB; swap 2,0 GiB |
| Disk virtual Host proyek | 20 GB |
| Nested virtualization | Nested VT-x/AMD-V diaktifkan pada VirtualBox |

### Guest VM

| Komponen | Konfigurasi |
|---|---|
| Nama VM | `ubuntu-guest` |
| Sistem operasi | Ubuntu Server 26.04.1 LTS (AMD64) |
| Tipe virtualisasi | KVM |
| vCPU | 2 |
| Memori maksimum Libvirt | 2048 MiB |
| Disk | QCOW2, kapasitas virtual 20 GiB |
| Lokasi disk | `/var/lib/libvirt/images/ubuntu-guest.qcow2` |
| Jaringan | `default` (NAT), model perangkat `virtio` |
| Grafis | SPICE |

**Catatan sumber daya:** Host proyek memiliki sekitar 1,9 GiB RAM, sedangkan Guest dialokasikan maksimum 2048 MiB. Alokasi tersebut berada di batas kapasitas Host. Pertimbangkan kondisi ini sebelum menjalankan pengujian beban.

## 4. Isi Repository

```text
project-virtualisasi-qemu-kvm-libvirt/
├── README.md
├── .gitignore
├── scripts/
│   ├── 01-instalasi-host.sh
│   ├── 02-verifikasi-host.sh
│   ├── 03-buat-guest-vm.sh
│   ├── 04-pemeriksaan-guest-vm.sh
│   ├── 05-pengujian-guest-vm.sh
│   ├── 06-pemantauan-host.sh
│   └── 07-ekspor-xml-aktual.sh
├── konfigurasi/
│   └── ubuntu-guest.xml
└── dokumentasi/
    ├── README.md
    ├── 01-persiapan-host/
    ├── 02-instalasi-konfigurasi/
    ├── 03-pembuatan-guest-vm/
    ├── 04-verifikasi/
    └── 05-pengujian/
```

Folder `dokumentasi/` menyimpan gambar yang diekstrak dari laporan PDF untuk memudahkan penelusuran. Gambar-gambar ini adalah ilustrasi/screenshot yang tertanam di laporan, bukan file screenshot asli yang terpisah dari sesi Terminal.

## 5. Urutan Implementasi

1. Aktifkan opsi **Nested VT-x/AMD-V** pada pengaturan prosesor VM Ubuntu di VirtualBox.
2. Pasang QEMU/KVM, Libvirt, `virtinst`, `virt-viewer`, dan `virt-manager` pada Ubuntu Host.
3. Verifikasi flag `svm`, perangkat `/dev/kvm`, versi QEMU/Libvirt, koneksi `qemu:///system`, serta jaringan virtual `default`.
4. Pastikan ISO Ubuntu Server tersedia pada direktori Downloads.
5. Buat Guest VM `ubuntu-guest` dengan `virt-install`, lalu selesaikan instalasi Ubuntu Server dari konsol Guest.
6. Periksa status VM, vCPU, memori, disk QCOW2, dan jaringan.
7. Jalankan pengujian dari Guest atau Host sesuai keterangan masing-masing script.

## 6. Script yang Disediakan

| File | Fungsi | Dijalankan pada |
|---|---|---|
| `01-instalasi-host.sh` | Memasang paket QEMU/KVM, Libvirt, dan alat pendukung | Ubuntu Host |
| `02-verifikasi-host.sh` | Memeriksa dukungan KVM, versi perangkat lunak, grup, dan jaringan | Ubuntu Host |
| `03-buat-guest-vm.sh` | Contoh pembuatan `ubuntu-guest` dengan `virt-install` | Ubuntu Host |
| `04-pemeriksaan-guest-vm.sh` | Memeriksa status dan konfigurasi Guest melalui Libvirt | Ubuntu Host |
| `05-pengujian-guest-vm.sh` | Menu pengujian CPU, memori, disk, jaringan, startup, dan stabilitas | Di dalam Guest |
| `06-pemantauan-host.sh` | Memantau proses QEMU dan menjalankan sysbench CPU pada Host | Ubuntu Host |
| `07-ekspor-xml-aktual.sh` | Mengekspor konfigurasi VM yang sebenarnya melalui `virsh dumpxml` | Ubuntu Host |

Script tidak dijalankan otomatis. Baca isinya terlebih dahulu, pastikan nama VM, lokasi ISO, dan ruang disk sesuai dengan perangkat yang digunakan.

## 7. Cara Menggunakan Script

Masuk ke direktori repository pada Ubuntu Host. Beri izin eksekusi pada script yang akan digunakan:

```bash
chmod +x scripts/*.sh
```

Jalankan script sesuai kebutuhan, misalnya:

```bash
./scripts/02-verifikasi-host.sh
```

Sebagian script menggunakan `sudo` di dalamnya. Jalankan dari akun pengguna biasa yang memiliki hak `sudo`, bukan dari sesi `sudo su`, agar variabel `HOME` dan lokasi ISO pengguna tidak keliru.

### Sebelum membuat VM

- Pastikan ISO `ubuntu-26.04.1-live-server-amd64.iso` tersedia di direktori `Downloads` akun pengguna.
- Pastikan jaringan Libvirt bernama `default` sudah aktif.
- Periksa ruang kosong pada filesystem yang menyimpan `/var/lib/libvirt/images`.
- Pastikan VM bernama `ubuntu-guest` belum ada. Script pembuatan VM akan berhenti jika domain dengan nama tersebut sudah terdaftar.
- Jangan menjalankan script pembuatan VM jika Guest VM yang sama sudah tersedia. Gunakan script pemeriksaan atau ekspor XML untuk VM yang sudah dibuat.

## 8. Ringkasan Hasil Pengujian dalam Laporan

Hasil berikut merupakan angka yang dicatat pada laporan proyek, bukan hasil eksekusi ulang script dalam repository ini.

| Parameter | Hasil yang dicatat | Keterangan |
|---|---|---|
| Startup Guest | 41,814 detik | Diukur dari dalam Guest menggunakan `systemd-analyze time` |
| CPU proses QEMU | Sekitar 2,3% saat idle dan hingga 188% saat Guest diberi beban dua worker | Diamati dari Host; bukan persentase CPU internal Guest |
| Memori Guest | 358 MB sebelum pengujian dan 365 MB setelah pengujian | Berdasarkan `free -m` di Guest |
| Operasi disk | Tulis sekitar 66 MB/s; baca sekitar 2,0 GB/s | Hasil baca dipengaruhi page cache; pengukuran baca direct I/O belum berhasil |
| Jaringan | 0% packet loss pada ping ke `8.8.8.8` dan `google.com` | IP Guest yang tercatat: `192.168.122.210` |
| Stabilitas | Dua stressor passed, nol failed dalam 58,50 detik | Pengujian dihentikan manual sebelum target 120 detik |
| Sysbench CPU | Dilakukan pada Host | Bukan hasil benchmark CPU Guest |

## 9. Batasan Pengujian

- Pengujian dilakukan pada satu Guest VM dengan satu konfigurasi sumber daya.
- Pengujian pembanding tanpa akselerasi KVM tidak dilakukan.
- Hasil `sysbench` yang tersedia berasal dari Host, bukan Guest.
- Pengukuran baca disk dipengaruhi page cache dan uji direct I/O belum berhasil.
- Uji stabilitas direncanakan 120 detik, tetapi catatan hasil menunjukkan pengujian dihentikan setelah 58,50 detik.
- Lingkungan Host memiliki sumber daya terbatas, sehingga hasil menggambarkan pengamatan pada konfigurasi proyek ini dan bukan benchmark skala industri.

## 10. Keamanan dan Privasi

Jangan mengunggah password, private key, token, file ISO, disk virtual `.qcow2`, atau data pribadi ke repository publik. Screenshot perlu diperiksa sebelum diunggah untuk memastikan tidak menampilkan password, alamat email pribadi, atau informasi lain yang tidak ingin dipublikasikan.

## 11. Konteks Akademik

Proyek: **Membangun Virtualisasi Menggunakan QEMU/KVM dan Libvirt**  
Mata Kuliah: Sistem Operasi  
Kelompok: 5  
Program Studi: Teknik Informatika  
Universitas Maritim Raja Ali Haji  
Tahun: 2026

---

Dokumentasi ini disusun berdasarkan laporan proyek Kelompok 5. Nilai dan spesifikasi mengikuti data yang tertulis dalam laporan; script dan XML merupakan artefak dokumentasi turunan.
