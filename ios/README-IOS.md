# Port iOS (fase 1): fondasi Darwin

Status: **belum pernah dikompilasi untuk Darwin atau dijalankan di perangkat.**
Cabang Linux/Android/Windows diperiksa sintaksnya dengan stub header; cabang
`__APPLE__` ditulis dari dokumentasi API dan belum diuji. Harapkan beberapa
error kompilasi pertama di Xcode.

## Yang sudah ada di patch ini

| Berkas | Perubahan |
|---|---|
| `runtime/guest_memory.cpp` | Jalur Darwin: bank fisik 512 MB lewat Mach memory entry + `vm_map` (tanpa `memfd_create`), cadangan berkas sementara ter-unlink, log diagnosis jika reservasi 4 GiB gagal di iOS |
| `runtime/crash.cpp` | SIGBUS diperlakukan seperti SIGSEGV di Darwin (watch tulis GPU), dump register lewat `uc_mcontext->__ss` |
| `runtime/signal_forward.h` | `pthread_kill` menggantikan `SYS_tgkill`/`gettid` |
| `runtime/platform.cpp` | Implementasi Apple: thread id, nama thread, QoS menggantikan affinity, waktu thread/CPU Mach, `MemoryState` (`os_proc_available_memory`) |
| `runtime/online/steam_apple.cpp` | Backend Steam kosong untuk Apple (steam.cpp khusus desktop); CMake memilihnya otomatis |
| `cmake/ios.cmake`, `ios/` | Bundle iOS, entitlement memori, Info.plist |

## Yang BELUM ada (fase berikutnya)

1. **Library game dibuat di Mac, bukan di perangkat.** Pipeline Android
   (toolchain APK menjalankan clang) tidak mungkin di iOS. Jalankan XenonRecomp
   dan clang di Mac terhadap ISO Anda, hasilnya disematkan ke
   `MW3.app/Frameworks` lalu ditandatangani. (Belum diverifikasi bahwa
   XenonRecomp bisa dibuild di macOS.)
2. **MoltenVK.** `runtime/gpu/vulkan/presenter.cpp` sudah memakai SDL3
   (`SDL_CreateWindow` + `SDL_Vulkan_CreateSurface`), jadi jalur surface
   seharusnya ikut. Yang perlu dicek: ekstensi `VK_KHR_portability_subset` pada
   pembuatan device, dan fitur Vulkan yang tidak ada di MoltenVK
   (`pipeline.cpp`).
3. **Entry point SDL di iOS.** `runtime/main.cpp` memakai `int main`; SDL3 di iOS
   biasanya butuh `SDL_main.h`.
4. **Path dan sandbox.** `install.cpp` membaca `/proc/self/exe`; `pacing_trace.cpp`
   membaca `/proc`. ISO dibaca lewat document picker atau folder Documents.
5. **Anggaran memori.** Footprint nyata belum diukur.

## Build IPA (di Mac)

    ios/build-ipa.sh [libmw3.dylib]

Menghasilkan `build-ios/MW3.ipa` tanpa tanda tangan. Tanda tangani dengan Apple ID
Anda (Sideloadly atau AltStore). Di iPhone: aktifkan Developer Mode, lalu
percayai profil developer. Info.plist sudah memuat teks izin jaringan lokal
(LAN) dan mikrofon (obrolan suara).

## Build manual (di Mac)

    cmake -S . -B build-ios -G Xcode \
        -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64 \
        -DMW2_IOS_BUNDLE_ID=com.contoh.mw3 -DMW2_IOS_TEAM_ID=ABCDE12345
    open build-ios/*.xcodeproj

Tanpa akun Apple Developer berbayar, entitlement di `ios/mw3.entitlements`
kemungkinan tidak bisa diaktifkan. Periksa hasilnya:

    codesign -d --entitlements - MW3.app

Saat boot, cari baris `guest space at host ...`. Jika reservasi gagal, lognya
menyebut errno dan sisa memori yang tersedia.

Lisensi repo ini GPL-3.0, dan turunannya juga. Jangan bagikan build yang berisi
kode turunan game.
