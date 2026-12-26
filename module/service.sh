#!/system/bin/sh
MODDIR="${0%/*}"
LOGFILE="$MODDIR/status.log"

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 60 ]; do
    sleep 2
    i=$((i + 1))
done
sleep 5

SF_FLAG="$(dumpsys SurfaceFlinger 2>/dev/null | grep -m1 'local_tonemap_screenshots:' | awk '{print $2}')"
HBM_PROP="$(getprop ro.vendor.display.array.hbm.backlight)"
MIN_PCT="$(dumpsys display 2>/dev/null | grep -m1 'minimumHdrPercentOfScreen:' | sed 's/.*minimumHdrPercentOfScreen: *\([0-9.]*\).*/\1/')"

{
    echo "timestamp=$(date '+%Y-%m-%d %H:%M:%S')"
    echo "sf.local_tonemap_screenshots=${SF_FLAG:-<unknown>}"
    echo "prop.ro.vendor.display.array.hbm.backlight=${HBM_PROP:-<empty>}"
    echo "display.minimumHdrPercentOfScreen=${MIN_PCT:-<unknown>}"
} > "$LOGFILE"

S1="卡顿修复:?"
[ "$SF_FLAG" = "false" ] && S1="卡顿修复:OK"
[ "$SF_FLAG" = "true" ] && S1="卡顿修复:FAIL"

S2="全应用2000nit:?"
case "$HBM_PROP" in
    *,4095) S2="全应用2000nit:OK" ;;
    *) S2="全应用2000nit:FAIL" ;;
esac

S3="小窗阈值:${MIN_PCT:-?}%"
[ "$MIN_PCT" = "0.05" ] && S3="小窗阈值:5%(OK)"

STATUS="[已自检] ${S1} | ${S2} | ${S3}"

if [ -f "$MODDIR/module.prop" ]; then
    sed -i "s|^description=.*|description=${STATUS}|" "$MODDIR/module.prop"
fi