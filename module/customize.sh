#!/system/bin/sh
ui_print "===================================================="
ui_print "  Nothing 4a 4K HDR Fix & Peak Unlock (v2.0)"
ui_print "===================================================="
ui_print "- Device : $(getprop ro.product.model) ($(getprop ro.product.device))"
ui_print "- Android: $(getprop ro.build.version.release) / $(getprop ro.build.display.id)"
ui_print "- [1] Fix 4K HDR fullscreen 300ms stutter (MouriMap off)"
ui_print "- [2] Unlock 2000 nits HDR peak for ALL apps (4079->4095)"
ui_print "- [3] Lower DisplayConfig HDR area threshold (20% -> 5%)"
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/system/vendor/etc/displayconfig/display_id_4630947107087237506.xml" 0 0 0644
ui_print "- Done! Reboot to apply and check KSU Manager status."