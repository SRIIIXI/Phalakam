# Light and lean desktop setup for FreeBSD 15.1
<br>This brief handbook describes step by step tasks to build a Wayland desktop for FreeBSD. The goal is to have labwc Window Manager and foot Terminal running. The motivation for this handbook are threefold.
<br>
<br>(1) Avoid FreeBSD's ports and package system. FreeBSD's packaging infrastructure have become bloated with unmanageble dependencies over the years.
<br>(2) Every package must be capable of being built using the Clang C compiler only.
<br>(3) Every package must be built using CMake. If a CMakeLists.txt is provided by upstream that shall be used, or else this project will create one such build file for that package.
<br>(4) Wherever needed FreeBSD patches shall be created.
<br>(5) Small tools shall be created instead of pulling in larger dependencies for small one time tasks.

## FreeBSD setup for display and wireless
### Graphics setup
<br>cd /root/external/drm-66-kmod
<br> fetch https://codeload.github.com/freebsd/drm-kmod/tar.gz/drm_v6.6.25_9?dummy=/freebsd-drm-kmod-6.6.25-drm_v6.6.25_9_GH0.tar.gz
<br>cd drm-kmod-drm_v6.6.25_9
<br>tar -xvf freebsd-drm-kmod-6.6.25-drm_v6.6.25_9_GH0.tar.gz
<br>Depending on your GPU type now pull the CMakeLists.txt
<br>For AMD GPU
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/drm-kmod/amd/CMakeLists.txt
<br>For Intel GPU
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/drm-kmod/intel/CMakeLists.txt
<br>mkdir build
<br>cd build
<br>cmake .. -DCMAKE_BUILD_TYPE=Release
<br><b>AMD Specific</b>
<br>make install_amdgpu
<br>Alternatively
<br>cp /root/external/drm-66-kmod/drm-kmod-drm_v6.6.25_9/amd/amdgpu/amdgpu.ko /boot/modules/amdgpu.ko
<br>sysrc kld_list+=amdgpu
<br><b>Intel Specific</b>
<br>make install_i915kms
<br>Alternatively
<br>cp /root/external/drm-66-kmod/drm-kmod-drm_v6.6.25_9/i915/i915kms.ko /boot/modules/i915kms.ko
<br># sysrc kld_list+=i915kms
<br>cd ..
<br>rm -rf build
<br>NVIDIA users are advised build direct from ports or install from packages


### Bluetooth firmware
<br><u>Bluetooth setup has no build task. We just need binary files</u>
<br>Intel Bluetooth: pkg install iwmbt-firmware (or build comms/iwmbt-firmware from Ports).
<br>Realtek Bluetooth: pkg install rtlbt-firmware (or build comms/rtlbt-firmware from Ports).
<br>Broadcom BCM2033: Load ubtbcmfw via kldload ubtbcmfw (or ubtbcmfw_load="YES" in /boot/loader.conf).

### rc.conf
<br><b>#Disable iwx interface when using Intel Wi-Fi otherwise it gets in race condition with iwlwifi</b>
<br><b>#Adjust the wireless interface names as per your machine</b>
<br><b>#Adjust the kld_list= line for Intel or NVIDIA</b>
<br>
<br>devmatch_blocklist="if_iwx"
<br>clear_tmp_enable="YES"
<br>syslogd_flags="-ss"
<br>hostname="Nilgiri"
<br>wlans_iwlwifi0="wlan0"
<br>ifconfig_wlan0="WPA SYNCDHCP"
<br>ifconfig_wlan0_ipv6="inet6 accept_rtadv"
<br>create_args_wlan0="country IN regdomain APAC"
<br>sshd_enable="YES"
<br>ntpd_enable="YES"
<br>ntpd_sync_on_start="YES"
<br>powerd_enable="YES"
<br>moused_nondefault_enable="NO"
<br>dumpdev="NO"
<br>kld_list="amdgpu"

### wpa_supplicant.conf
<br>ctrl_interface=/var/run/wpa_supplicant
<br>ctrl_interface_group=wheel
<br>eapol_version=2
<br>ap_scan=1
<br>fast_reauth=1
<br>
<br>network={
<br>        ssid=<b>[Your SSID]</b>
<br>        psk=<b>[Your PSK]</b>
<br>}

### loader.conf
<br>security.bsd.allow_destructive_dtrace=0
<br>if_iwlwifi_load="YES"
<br><b>#Adjust the wireless interface names as per your machine</b>

---
## External Pacakage build staging
<br>To be staged in /root/external
<br>For example for building CMake create the path /root/external/cmake
<br>Create the per package directories

### Enforce Clang as the system compiler
<br> Put the following lines in /etc/make.conf
<br>CC=clang
<br>CXX=clang++
<br>CPP=clang-cpp

### CMake
<br>cd /root/external/cmake
<br>fetch https://github.com/Kitware/CMake/releases/download/v4.5.1/cmake-4.5.1.tar.gz
<br>tar -zxvf cmake-4.5.1.tar.gz
<br>cd cmake-4.5.1
<br>./bootstrap --prefix=/usr/local
<br>make
<br>make install
<br>make clean

### Zlib
<br>cd /root/external/zlib
<br>fetch https://github.com/madler/zlib/archive/refs/heads/develop.zip
<br>unzip develop.zip
<br>cd zlib-develop
<br>mkdir build
<br>cd build
<br>cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_LIBDIR=lib -DZLIB_BUILD_SHARED=ON -DZLIB_BUILD_STATIC=ON -DZLIB_BUILD_TESTING=OFF -DZLIB_INSTALL=ON
<br>make
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### PERL
<br>cd /root/external/perl
<br>fetch https://www.cpan.org/src/5.0/perl-5.44.0.tar.gz
<br>tar -xvf perl-5.44.0.tar.gz
<br>cd perl-5.44.0
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/perl/CMakeLists.txt
<br>mkdir build
<br>cd build
<br>cmake ..
<br>cmake --build .
<br>cmake --install .
<br>cd ..
<br>rm -rf build/

### OpenSSL
<br>cd /root/external/curl
<br>fetch https://github.com/openssl/openssl/archive/refs/heads/master.zip
<br>unzip master.zip
<br>cd openssl-master
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/openssl/CMakeLists.txt
<br>mkdir build
<br>cd build
<br>cmake .. -DCMAKE_PREFIX_PATH=/usr/local -DOPENSSL_INSTALL_PREFIX=/usr/local -DZLIB_ROOT=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>cmake --build .
<br>cmake --build . --target openssl_install
<br>cmake --build . --target openssl_clean
<br>cd ..
<br>rm -rf build/

### CURL
<br>cd /root/external/curl
<br>fetch https://github.com/curl/curl/archive/refs/heads/master.zip
<br>unzip master.zip
<br> cd curl-master
<br>mkdir build
<br>cd build
<br>cmake .. -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_PREFIX_PATH=/usr/local -DOPENSSL_ROOT_DIR=/usr/local -DZLIB_ROOT=/usr/local -DCURL_USE_OPENSSL=ON -DCURL_ZLIB=ON -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF -DCURL_USE_GSSAPI=OFF -DUSE_LIBIDN2=OFF -DUSE_NGHTTP2=OFF -DCURL_BROTLI=OFF -DCURL_ZSTD=OFF -DBUILD_CURL_EXE=ON -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=ON -DBUILD_EXAMPLES=OFF -DBUILD_TESTING=OFF -DBUILD_LIBCURL_DOCS=OFF -DBUILD_MISC_DOCS=OFF
<br>make
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### Ninja
<br>cd /root/external/ninja
<br>fetch https://github.com/ninja-build/ninja/archive/refs/heads/master.zip
<br>unzip master.zip
<br>cd  ninja-master
<br>mkdir build
<br>cd build
<br>cmake .. -DCMAKE_PREFIX_PATH=/usr/local -DBUILD_TESTING=OFF -DCMAKE_BUILD_TYPE=Release
<br>make
<br>make install
<br>clean clean
<br>cd ..
<br>rm -rf build/

### Git
<br>cd /root/external/git
<br>fetch https://github.com/git/git/archive/refs/heads/master.zip
<br>unzip master.zip
<br>cd  git-master
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/git/CMakeLists.txt
<br>mkdir build
<br>cd build
<br>cmake -G Ninja .. -DGIT_INSTALL_PREFIX=/usr/local -DZLIB_ROOT=/usr/local -DOPENSSL_ROOT=/usr/local -DCURL_ROOT=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make
<br>make install
<br>clean clean
<br>cd ..
<br>rm -rf build/

### libdrm
#### Step 1: Build and install the host fourcc table generator (skip if already in /usr/local/bin)
<br>mkdir -p /root/external/gen_table_fourcc
<br>cd /root/external/gen_table_fourcc
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/gen_table_fourcc.c
<br>cc -O2 -o gen_table_fourcc gen_table_fourcc.c && strip gen_table_fourcc
<br>install -m 0755 gen_table_fourcc /usr/local/bin/gen_table_fourcc
#### Step 2: Fetch and verify pristine upstream libdrm 2.4.134
<br>mkdir -p /root/external/libdrm/third_party
<br>cd /root/external/libdrm/third_party
<br>fetch https://dri.freedesktop.org/libdrm/libdrm-2.4.134.tar.xz
<br>sha256 libdrm-2.4.134.tar.xz
<br>
#### Expected SHA256: ac5e74d157830eb8bee44c6a6bf3ad49774ef0dd2a72bdad74a8f20308b52a95
<br>tar xf libdrm-2.4.134.tar.xz && mv libdrm-2.4.134 libdrm
#### Step 3: Fetch CMake build layer files into cmake/libdrm (keep third_party/libdrm untouched)
<br>mkdir -p /root/external/libdrm/cmake/libdrm
<br>cd /root/external/libdrm/cmake/libdrm
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/CMakeLists.txt
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/symcheck.sh
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/config.h.in
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/libdrm.pc.in
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libdrm/libdrm_amdgpu.pc.in
<br>chmod +x symcheck.sh
#### Step 4: Configure, build, test, and install libdrm into /root/external/libdrm/stage
<br>cd /root/external/libdrm
<br>cmake -G Ninja -S cmake/libdrm -B build/libdrm -DLIBDRM_SRC_DIR=/root/external/libdrm/third_party/libdrm -DLIBDRM_FOURCC_TOOL=/usr/local/bin/gen_table_fourcc -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/root/external/libdrm/stage
<br>cmake --build build/libdrm
<br>ctest --test-dir build/libdrm
<br>cmake --install build/libdrm
#### Step 5: Verify pkg-config output
<br>find /root/external/libdrm/stage -maxdepth 4 | sort
<br>PKG_CONFIG_PATH=/root/external/libdrm/stage/libdata/pkgconfig pkg-config --cflags --libs libdrm

### libffi
<br>cd /root/external/libffi
<br>fetch -o libffi.tar.gz https://github.com/libffi/libffi/releases/download/v3.8.3/libffi-3.8.3.tar.gz
<br>tar -xzf libffi-3.8.3.tar.gz
<br>cd libffi-3.8.3
<br>mkdir -p build
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libffi/CMakeLists.txt
<br>cd build
<br> cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### expat
<br>cd /root/external/expat
<br>fetch https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-2.11.0.tar.gz
<br>tar -xvxf expat-2.11.0.tar.gz
<br>cd expat-2.11.0
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_EXAMPLES=OFF  -DEXPAT_BUILD_DOCS=OFF
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### libxml2
<br>cd /root/external/libxml2
<br>fetch https://gitlab.gnome.org/GNOME/libxml2/-/archive/v2.15.4/libxml2-v2.15.4.zip
<br>unzip libxml2-v2.15.4.zip
<br>cd libxml2-v2.15.4
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DLIBXML2_WITH_PYTHON=OFF -DLIBXML2_WITH_TESTS=OFF -DLIBXML2_WITH_PROGRAMS=OFF -DLIBXML2_WITH_LZMA=OFF -DLIBXML2_WITH_ZLIB=ON
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### wayland
<br>cd /root/external/wayland
<br>fetch https://gitlab.freedesktop.org/wayland/wayland/-/releases/1.26.0/downloads/wayland-1.26.0.tar.xz
<br>tar -xf wayland-1.26.0.tar.xz
<br>cd wayland-1.26.0
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/wayland/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### wayland-protocol
<br>cd /root/external/wayland-protocol
<br>fetch https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases/1.50/downloads/wayland-protocols-1.50.tar.xz
<br> tar -xf wayland-protocols-1.50.tar.xz
<br>cd wayland-protocols-1.50
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/wayland_protocol/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_INSTALL_PREFIX=/usr/local -DWL_PROTO_VERSION=1.50
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### pixman
<br>cd /root/external/pixman
<br>fetch https://www.cairographics.org/releases/pixman-0.46.4.tar.gz
<br>tar -xzvf pixman-0.46.4.tar.gz
<br>cd pixman-0.46.4
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/pixman/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### xkbcommon
<br>cd /root/external/xkbcommon
<br>fetch https://github.com/xkbcommon/libxkbcommon/archive/refs/tags/xkbcommon-1.13.2.tar.gz
<br>tar -xvf xkbcommon-1.13.2.tar.gz
<br>cd libxkbcommon-xkbcommon-1.13.2
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/xkbcommon/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### mtdev
<br>cd /root/external/mtdev
<br>fetch https://bitmath.org/code/mtdev/mtdev-1.1.7.tar.bz2
<br>tar -xf mtdev-1.1.7.tar.bz2
<br>cd mtdev-1.1.7
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/mtdev/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### libevdev
<br>cd /root/external/libevdev
<br>fetch https://www.freedesktop.org/software/libevdev/libevdev-1.13.3.tar.xz
<br>tar -xf libevdev-1.13.3.tar.xz
<br>cd libevdev-1.13.3
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libevdev/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/

### libseat
<br>cd /root/external/libseat
<br>fetch https://git.sr.ht/~kennylevinsen/seatd/archive/0.9.1.tar.gz
<br>tar -xf 0.9.1.tar.gz
<br> cd seatd-0.9.1
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libseat/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/
<br>cd /usr/local/etc/rc.d/
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/blob/main/libseat/seatd.sh
<br>chmod +x /usr/local/etc/rc.d/seatd
<br>sysrc seatd_enable="YES"
<br>service seatd start

### libinput
<br>cd /root/external/libinput
<br>fetch https://gitlab.freedesktop.org/libinput/libinput/-/archive/1.27.0/libinput-1.27.0.tar.gz
<br>tar -xvf libinput-1.27.0.tar.gz
<br>cd libinput-1.27.0
<br>fetch https://github.com/SRIIIXI/TreOnzDeskop/raw/refs/heads/main/libinput/CMakeLists.txt
<br>mkdir -p build
<br>cd build
<br>cmake .. -DCMAKE_C_COMPILER=clang -DCMAKE_C_FLAGS="-O2 -pipe" -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make -j"$(sysctl -n hw.ncpu)"
<br>make install
<br>make clean
<br>cd ..
<br>rm -rf build/
