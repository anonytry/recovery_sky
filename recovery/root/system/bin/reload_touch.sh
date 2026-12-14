#!/system/bin/sh

[ -f /tmp/fox_touch_reloaded ] && exit 0

LOGMSG() {
    echo "I:touch: $@" >> /tmp/recovery.log
}

kver="$(uname -r 2>/dev/null)"

find_module() {
    name="$1"
    case "$kver" in
        5.10.*)
            find /modules_touch /vendor_dlkm /vendor /system/lib64 -name "$name.ko" 2>/dev/null
            ;;
        *)
            # Never load 5.10 prebuilts on 6.6+ / mainline kernels
            find /vendor_dlkm /vendor -name "$name.ko" 2>/dev/null
            ;;
    esac
}

reload_one() {
    name="$1"
    if ! grep -q "^$name " /proc/modules 2>/dev/null; then
        LOGMSG "$name is not a loaded module; skipping"
        return
    fi

    modules="$(find_module "$name")"
    if [ -z "$modules" ]; then
        LOGMSG "$name.ko not found for $kver; keeping active driver"
        return
    fi

    LOGMSG "reloading $name ($kver)"
    out="$(rmmod "$name" 2>&1)"
    [ -n "$out" ] && LOGMSG "rmmod $name: $out"
    sleep 1

    for module in $modules; do
        out="$(insmod "$module" 2>&1)"
        rc=$?
        [ -n "$out" ] && LOGMSG "insmod $module: $out"
        if [ "$rc" -eq 0 ]; then
            LOGMSG "loaded $module"
            break
        fi
    done
    sleep 1
}

LOGMSG "reload start (kernel=$kver)"

bound=0
if [ -d /vendor/firmware ] && [ -d /firmware_touch ]; then
    if mount -o bind /firmware_touch /vendor/firmware 2>/dev/null; then
        bound=1
        LOGMSG "bind-mounted firmware over /vendor/firmware"
    fi
fi

reload_one nvt_36672c
reload_one fts_8720

dmesg 2>/dev/null | grep -i -E 'fts_ts|nvt|focaltech|novatek' | tail -n 12 | while read -r line; do
    LOGMSG "dmesg: $line"
done

if [ "$bound" -eq 1 ]; then
    umount /vendor/firmware 2>/dev/null
fi
touch /tmp/fox_touch_reloaded
LOGMSG "reload done"
