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
<br> To be staged in /root/external
<br> For example for building CMake create the path /root/external/cmake

### CMake
<br>cd /root/external/cmake
<br>fetch https://github.com/Kitware/CMake/releases/download/v4.5.1/cmake-4.5.1.tar.gz
<br>tar -zxvf cmake-4.5.1.tar.gz
<br>cd cmake-4.5.1
<br>./bootstrap --prefix=/usr/local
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
<br> To be staged in /root/external
<br> For example for building CMake create the path /root/external/cmake

### CMake
<br>cd /root/external/cmake
<br>fetch https://github.com/Kitware/CMake/releases/download/v4.5.1/cmake-4.5.1.tar.gz
<br>tar -zxvf cmake-4.5.1.tar.gz
<br>cd cmake-4.5.1
<br>./bootstrap --prefix=/usr/local
<br>make
<br>make install
<br>make clean
