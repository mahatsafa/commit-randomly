# EVM-FAT: Tabel Alokasi Klaster Berkas Virtual

Sistem ini mereplikasi logika File Allocation Table (FAT) klasik di atas Ethereum Virtual Machine untuk mengelola berkas terfragmentasi dalam blok memori terdistribusi. Setiap tahap mengeksplorasi konsep Solidity modern mulai dari struktur data rantai klaster, kontrol akses POSIX, hingga optimasi inline assembly Yul.

**Language:** Solidity

**Run:** npx hardhat test

## Progress log

- 2026-12-25 16:12 — feat: initialize virtual FAT entry structures and cluster table storage
- 2026-12-25 16:57 — feat: implement linked cluster allocation and chain traversal
- 2026-12-26 08:56 — feat: add POSIX permissions with access checks and custom errors
- 2026-12-26 10:04 — feat: add event logging for file and cluster operations
- 2026-12-26 10:17 — feat: add cluster SHA-256 integrity verification interface
- 2026-12-26 17:38 — feat: optimize cluster metadata extraction using inline Yul assembly
- 2026-12-26 18:31 — feat: add disk defragmentation and cluster cleanup functions to FAT
