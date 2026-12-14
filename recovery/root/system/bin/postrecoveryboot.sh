#!/sbin/sh

if [ -x /system/bin/fox_fix_data_users.sh ]; then
    /system/bin/fox_fix_data_users.sh
fi

if [ ! -f /tmp/fox_touch_reloaded ] && [ -x /system/bin/reload_touch.sh ]; then
    /system/bin/reload_touch.sh
fi

mkdir -p /data/media
mkdir -p /tmp/install/bin

if ls /data/gsi/ota/*-cow-img.img > /dev/null 2>&1; then
    echo "I:WARNING: pending system update found in /data/gsi/ota." >> /tmp/recovery.log
    echo "I:WARNING: do NOT format or wipe data before the new system boots once." >> /tmp/recovery.log
fi

exit 0
