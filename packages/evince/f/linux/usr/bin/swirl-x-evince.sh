#!/usr/bin/dash
# swirl-x.sh INST PROGRAM [ARGS] - run one Linux program on its own X display :INST (shown by gxlinux)
OPEN=; if [ "$1" = open ]; then OPEN=1; shift; fi
INST=$1; shift
export SWIRL_INST=$INST DISPLAY=:$INST HOME=/home/user GDK_BACKEND=x11 NO_AT_BRIDGE=1 GSETTINGS_BACKEND=memory
export GIO_MODULE_DIR=/usr/lib/x86_64-linux-gnu/gio/modules SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
export LIBGL_DRIVERS_PATH=/usr/lib/x86_64-linux-gnu/dri MESA_LOADER_DRIVER_OVERRIDE=swrast LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=0
NAME=${1##*/}
# r187: launch timer - swirl-xwin adds the moment the first window appears
export SWIRL_LAUNCH_LOG=/system/debug/launch-$NAME.txt
read SWIRL_T0 REST < /proc/uptime; export SWIRL_T0
echo "started $NAME at ${SWIRL_T0}s after boot" > $SWIRL_LAUNCH_LOG
if [ "$NAME" = gimp ]; then P=$1; shift; set -- "$P" --no-splash "$@"; fi
[ -d /usr/share/swirl-x/$NAME/schemas ] && export GSETTINGS_SCHEMA_DIR=/usr/share/swirl-x/$NAME/schemas
[ -f /usr/share/swirl-x/$NAME/loaders.cache ] && export GDK_PIXBUF_MODULE_FILE=/usr/share/swirl-x/$NAME/loaders.cache
[ -f /usr/share/swirl-x/$NAME/gtk-3.0/settings.ini ] && export XDG_CONFIG_DIRS=/usr/share/swirl-x/$NAME:/etc/xdg
# the file to open, if any (kept in a file so that spaces survive)
FILE=$(/usr/bin/cat /home/user/.lx/file$INST 2> /dev/null)
if [ -n "$FILE" ]; then set -- "$@" "$FILE"; fi
if [ -n "$OPEN" ]; then LD_PRELOAD=/usr/lib/swirl-nonroot.so exec "$@"; fi
SZ=$(/usr/bin/cat /home/user/.lx/screen 2> /dev/null)
[ -n "$SZ" ] || SZ=1366x768
# twice as wide: the main window on the left, dialogs on the right, so nothing covers anything
W=${SZ%x*}; H=${SZ#*x}; SZ=$((W*2))x$H
/usr/bin/Xvfb :$INST +iglx -screen 0 ${SZ}x24 -nolisten tcp -noreset > /system/debug/x-server$INST.txt 2>&1 &
XPID=$!
n=0
while [ $n -lt 300 ]; do
  /usr/bin/xdpyinfo > /dev/null 2>&1 && break
  kill -0 $XPID 2> /dev/null || break
  /usr/bin/sleep 0.2; n=$((n+1))
done
/usr/bin/swirl-clipd :$INST 2> /system/debug/clipd$INST.txt &
CPID=$!
( while :; do /usr/bin/swirl-xwin $INST >> /tmp/xb$INST.log 2>&1; /usr/bin/sleep 2; done ) &
BPID=$!
/usr/bin/sleep 0.3
read T REST < /proc/uptime; echo "display ready at ${T}s" >> $SWIRL_LAUNCH_LOG
LD_PRELOAD=/usr/lib/swirl-nonroot.so "$@" > /system/debug/x-app-$NAME.txt 2>&1
kill $CPID $BPID $XPID 2> /dev/null
