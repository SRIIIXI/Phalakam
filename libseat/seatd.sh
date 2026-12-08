#!/bin/sh

# PROVIDE: seatd
# REQUIRE: DAEMON
# KEYWORD: shutdown

. /etc/rc.subr

name="seatd"
rcvar="seatd_enable"

command="/usr/local/bin/${name}"
pidfile="/var/run/${name}.pid"

load_rc_config $name

seatd_sock="${seatd_sock:-/var/run/seatd.sock}"
seatd_group="${seatd_group:-video}"
seatd_loglevel="${seatd_loglevel:-info}"

command_args="-g ${seatd_group} -l ${seatd_loglevel}"
start_cmd="seatd_start"
stop_postcmd="seatd_cleanup"

seatd_start()
{
    if [ ! -x "${command}" ]; then
        warn "${command} is not executable"
        return 1
    fi

    rm -f "${seatd_sock}"
    /usr/sbin/daemon -p "${pidfile}" -u root -- "${command}" ${command_args}
}

seatd_cleanup()
{
    rm -f "${seatd_sock}" "${pidfile}"
}

run_rc_command "$1"