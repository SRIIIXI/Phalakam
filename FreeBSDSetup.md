### Graphics setup
<br> Install drm-kmod from packages or /usr/ports/graphics/drm-66-kmod from ports
<br> Prefer ports if possible

### Bluetooth firmware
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

### External Pacakage build staging
<br>To be staged in /root/external
<br>For example for building CMake create the path /root/external/cmake
<br>Create the per package directories

### Enforce Clang as the system compiler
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
<br>fetch https://github.com/SRIIIXI/Phalakam/blob/main/perl/CMakeLists.txt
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
<br>fetch https://github.com/SRIIIXI/Phalakam/blob/main/openssl/CMakeLists.txt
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
<br>fetch https://github.com/SRIIIXI/Phalakam/blob/main/git/CMakeLists.txt
<br>mkdir build
<br>cd build
<br>cmake -G Ninja .. -DGIT_INSTALL_PREFIX=/usr/local -DZLIB_ROOT=/usr/local -DOPENSSL_ROOT=/usr/local -DCURL_ROOT=/usr/local -DCMAKE_BUILD_TYPE=Release
<br>make
<br>make install
<br>clean clean
<br>cd ..
<br>rm -rf build/
