#!/usr/bin/dash
# swirl-x.sh INST PROGRAM [ARGS] - run one Linux program on its own X display :INST (shown by gxlinux)
INST=$1; shift
export SWIRL_INST=$INST DISPLAY=:$INST HOME=/home/user GDK_BACKEND=x11 NO_AT_BRIDGE=1 GSETTINGS_BACKEND=memory
export GIO_MODULE_DIR=/usr/lib/x86_64-linux-gnu/gio/modules SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
export LIBGL_DRIVERS_PATH=/usr/lib/x86_64-linux-gnu/dri MESA_LOADER_DRIVER_OVERRIDE=swrast LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=0
NAME=${1##*/}
[ -d /usr/share/swirl-x/$NAME/schemas ] && export GSETTINGS_SCHEMA_DIR=/usr/share/swirl-x/$NAME/schemas
SZ=$(/usr/bin/cat /home/user/.lx/screen 2> /dev/null)
[ -n "$SZ" ] || SZ=1366x768
/usr/bin/Xvfb :$INST +iglx -screen 0 ${SZ}x24 -nolisten tcp -noreset > /system/debug/x-server$INST.txt 2>&1 &
XPID=$!
n=0
while [ $n -lt 60 ]; do
  /usr/bin/xdpyinfo > /dev/null 2>&1 && break
  kill -0 $XPID 2> /dev/null || break
  /usr/bin/sleep 1; n=$((n+1))
done
/usr/bin/swirl-clipd :$INST 2> /system/debug/clipd$INST.txt &
CPID=$!
( while :; do /usr/bin/xbridge /tmp/.X11-unix/X$INST >> /tmp/xb$INST.log 2>&1; /usr/bin/sleep 2; done ) &
BPID=$!
# every window fills the screen, no second title bar
/usr/bin/matchbox-window-manager -use_titlebar no > /system/debug/x-wm$INST.txt 2>&1 &
WPID=$!
/usr/bin/sleep 1
"$@" > /system/debug/x-app-$NAME.txt 2>&1
kill $WPID $CPID $BPID $XPID 2> /dev/null
