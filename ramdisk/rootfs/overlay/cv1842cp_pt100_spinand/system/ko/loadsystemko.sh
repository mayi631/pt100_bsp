#!/bin/sh
${CVI_SHOPTS}
#
# Define kernel modules sequence
#

modules_seq="
/system/ko/cv184x_osal.ko
/system/ko/cv184x_base.ko
/system/ko/cv184x_tde.ko
/system/ko/cvi_ipcm.ko
/system/ko/pt100_mcu.ko
/system/ko/pt100_head.ko
/system/ko/hyn_ts.ko
/system/ko/bmtpu.ko
"

# SD0_PWR_EN pinmux to gpio as TP interrupt
devmem 0x03001038 32 3

#
# Start to insert kernel modules
#
head_ignore_temperature=0
if [ -r /mnt/data/head-temperature.conf ]; then
    head_ignore_temperature=$(awk -F= '
        { sub(/\r$/, "") }
        /^[[:space:]]*(#|$)/ { next }
        NF == 2 && $1 == "temperature_protection" && $2 ~ /^[01]$/ {
            protection = $2
            seen++
            next
        }
        { invalid = 1 }
        END { print (!invalid && seen == 1 && protection == "0") ? 1 : 0 }
    ' /mnt/data/head-temperature.conf)
fi
if [ -n "$modules_seq" ]; then
    for mod in $modules_seq; do
        if [ "$mod" = /system/ko/pt100_head.ko ]; then
            if [ "$head_ignore_temperature" = 1 ]; then
                echo "PT100 head: temperature protection OFF (persistent diagnostic setting)"
                insmod "$mod" diagnostic_ignore_temperature=1
            else
                echo "PT100 head: temperature protection ON"
                insmod "$mod"
            fi
        else
            insmod "$mod"
        fi
    done
fi

# 640*480*4/1024=1200, double buffer 2400 KB. 270 degree rotation
insmod /system/ko/cv184x_gfbg.ko video="gfbg:vram0_size:2400" tde_rot=2

echo 3 > /proc/sys/vm/drop_caches
dmesg -n 4

exit $?
