# 01 - libdrm from upstream

Status: DRAFT. Everything marked UNVERIFIED has not been run.

## Goal
Core libdrm built from pristine upstream with our own CMake layer. No ports.
Invariant: `third_party/libdrm` is never edited; all changes live in `cmake/libdrm/` and `patches/libdrm/`.

## Inputs
- Upstream: libdrm 2.4.134 (git tag `libdrm-2.4.134`)
- Tarball: https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz
- SHA256: ac5e74d157830eb8bee44c6a6bf3ad49774ef0dd2a72bdad74a8f20308b52a95
- Upstream build system: Meson only (no CMakeLists.txt) -> CMake layer is ours.

## Layout
    third_party/libdrm/     pristine upstream
    cmake/libdrm/           CMakeLists.txt, config.h.in, libdrm.pc.in
    patches/libdrm/         FreeBSD patches (none known yet)
    build/libdrm/           out-of-tree build
    stage/                  install prefix (keeps clear of /usr/local and any installed drm packages)

## Commands (UNVERIFIED)
    mkdir -p third_party && cd third_party
    fetch https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz
    sha256 libdrm-2.4.134.tar.xz        # must match the SHA256 above
    tar xf libdrm-2.4.134.tar.xz && mv libdrm-2.4.134 libdrm
    cd ..
    cmake -S cmake/libdrm -B build/libdrm \
          -DLIBDRM_SRC_DIR=$PWD/third_party/libdrm \
          -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$PWD/stage
    cmake --build build/libdrm
    ctest --test-dir build/libdrm
    cmake --install build/libdrm

Host build-time tools needed: cmake >= 3.20, a C compiler, and for the optional symbol ctest: sh, awk, sed, nm (all FreeBSD base). No Python.
The fourcc table generator is our own C tool (`cmake/libdrm/gen_table_fourcc.c`), built in-tree. For a cross build, pass a host-built binary: `-DLIBDRM_FOURCC_TOOL=/path/to/gen_table_fourcc`.
Log the cmake decision in DECISIONS.md.

## What the layer reproduces from upstream meson.build
- config.h feature checks (atomics, sysctl.h, sys/select.h, alloca.h, major/minor/makedev, open_memstream, visibility, endianness)
- five core sources: xf86drm.c, xf86drmHash.c, xf86drmRandom.c, xf86drmSL.c, xf86drmMode.c
- generated_static_table_fourcc.h via our C replacement of gen_table_fourcc.py (same rules, same output text)
- soname libdrm.so.2, version 2.134.0, hidden visibility
- header install (xf86drm.h, xf86drmMode.h, libsync.h, include/drm/*.h into include/libdrm/) and libdrm.pc
- exported-symbol check as a ctest via `symcheck.sh` (replaces symbols-check.py; fails only if a listed symbol is NOT exported, extras are warnings)

## AMD GPU (libdrm_amdgpu) - ON by default (UNVERIFIED)
`-DLIBDRM_AMDGPU=OFF` to drop it. Builds libdrm_amdgpu.so.1.134.0 from amdgpu/*.c, installs amdgpu.h, libdrm_amdgpu.pc and data/amdgpu.ids (share/libdrm).
The layer fails configure if upstream amdgpu/meson.build lists different .c files than the layer (guard against source-list drift).
Runtime: amdgpu.ids is looked up at the compiled-in path; override with env AMDGPU_ASIC_ID_TABLE_PATHS (needs secure_getenv; check HAVE_SECURE_GETENV in config.h on your FreeBSD).
Kernel side is separate: drm-66-kmod and `kld_list="amdgpu"` from the host setup. libdrm_amdgpu is userspace only.

## Not covered (all off)
intel, nouveau, radeon, omap, exynos, freedreno, tegra, vc4, etnaviv, vmwgfx, man pages, data/, tests/.

## Patch notes
None known. Upstream already has FreeBSD handling (sysctl.h include order). Record any patch here and in PATCHES.md.

## Verification
- `ctest` passes core-symbols-check and amdgpu-symbols-check
- `pkg-config --cflags --libs libdrm` (with PKG_CONFIG_PATH=stage/libdata/pkgconfig) prints -I.../include -I.../include/libdrm -L... -ldrm
- Step 02 (dumb-buffer modeset test) links against stage/ and sets a mode

## One-time validation of the C generator (any machine that has python3; not the build host)
    python3 third_party/libdrm/gen_table_fourcc.py third_party/libdrm/include/drm/drm_fourcc.h /tmp/py.h
    build/libdrm/gen_table_fourcc third_party/libdrm/include/drm/drm_fourcc.h /tmp/c.h
    cmp /tmp/py.h /tmp/c.h
If they differ, record the diff here and send it. Only the first table lines are a known risk: the INVALID entry name differs between libdrm versions (`INVALID` vs `INVALID_MODIFIER`).
Sandbox test so far: C output byte-identical to a Python reconstruction of the script, on the Linux kernel's drm_fourcc.h (63 lines) and on edge-case input. The reconstruction is from published fragments of the script, not the 2.4.134 file itself.

## Deviations
(fill in from your run)

## Rollback
    rm -rf build/libdrm stage third_party/libdrm
