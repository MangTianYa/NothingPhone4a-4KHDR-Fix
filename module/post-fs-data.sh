#!/system/bin/sh
# Runs before Zygote/system_server/SystemUI start
if command -v resetprop >/dev/null 2>&1; then
    resetprop -n debug.sf.local_tonemap_screenshots false
    resetprop -n ro.vendor.display.array.hbm.backlight "3515,3579,3754,4095"
else
    setprop debug.sf.local_tonemap_screenshots false
fi