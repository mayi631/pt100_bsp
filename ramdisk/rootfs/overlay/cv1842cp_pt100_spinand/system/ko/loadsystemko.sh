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

if ! (
    for motion_mux in 0x0300103c 0x030010d0 0x030010d4 0x030010d8 0x030010dc; do
        motion_value=$(devmem "$motion_mux" 32) || exit 1
        devmem "$motion_mux" 32 "$(( (motion_value & ~7) | 3 ))" || exit 1
    done
    for motion_pad in 0x03001908 0x05027058 0x0502705c 0x05027060 0x05027064; do
        motion_value=$(devmem "$motion_pad" 32) || exit 1
        devmem "$motion_pad" 32 "$(( (motion_value & ~12) | 4 ))" || exit 1
    done
    motion_value=$(devmem 0x03020004 32) || exit 1
    devmem 0x03020004 32 "$(( motion_value & ~(1 << 15) ))" || exit 1
    motion_value=$(devmem 0x05021004 32) || exit 1
    devmem 0x05021004 32 "$(( motion_value & ~(15 << 18) ))" || exit 1
); then
    echo "PT100 motion inputs unavailable; printing requires valid sensor pinmux"
fi

#
# Start to insert kernel modules
#
if [ -n "$modules_seq" ]; then
    for mod in $modules_seq; do
        if [ "$mod" = /system/ko/pt100_head.ko ] && [ -f /mnt/data/pt100-head-v9.ko ]; then
            if [ "$(sha256sum /mnt/data/pt100-head-v9.ko | cut -d ' ' -f 1)" = c906004190ff31dba8a257e2b6ec156d2e93fecc286dee9eb668061b620d51e2 ] &&
               [ "$(sha256sum /mnt/data/pt100-encoder-v9.ko | cut -d ' ' -f 1)" = 414b11907eb6f7ef7bf020316c89f661014efafda310dfe854fd086855483754 ] &&
               insmod /mnt/data/pt100-encoder-v9.ko; then
                if ! insmod /mnt/data/pt100-head-v9.ko balance_hv_sides=1 display_irq=53; then
                    rmmod pt100_encoder
                    echo 'PT100 V9 head unavailable; album printing disabled'
                    insmod "$mod"
                fi
            else
                echo 'PT100 V9 checksum or encoder failure; album printing disabled'
                insmod "$mod"
            fi
        elif [ "$mod" = /system/ko/pt100_head.ko ] && [ -f /mnt/data/pt100-head-v8.ko ]; then
            if [ "$(sha256sum /mnt/data/pt100-head-v8.ko | cut -d ' ' -f 1)" = 58c44e59fd2a46ecc2aa9e284301a5b401cc7e7b4e9f02d7779fd283b02c03fa ]; then
                insmod /mnt/data/pt100-head-v8.ko balance_hv_sides=1 || insmod "$mod"
            else
                echo 'PT100 V8 checksum mismatch; album printing unavailable'
                insmod "$mod"
            fi
        elif [ "$mod" = /system/ko/pt100_head.ko ] && [ -f /mnt/data/pt100-head-v7.ko ]; then
            if [ "$(sha256sum /mnt/data/pt100-head-v7.ko | cut -d ' ' -f 1)" = 6a58d4c5ea9160e0bbe386d29760e24bfd7b0d612d1d39f5be856ea527c7d5f7 ]; then
                insmod /mnt/data/pt100-head-v7.ko balance_hv_sides=1 || insmod "$mod"
            else
                echo 'PT100 V7 checksum mismatch; album printing unavailable'
                insmod "$mod"
            fi
        elif [ "$mod" = /system/ko/pt100_head.ko ] && [ -f /mnt/data/pt100-head-demo.ko ]; then
            if [ "$(sha256sum /mnt/data/pt100-head-demo.ko | cut -d ' ' -f 1)" = 08da9e9b6eb93fce90372d445f2c451c8e46d6d5c6f93a5ed6316bef47f7208c ]; then
                insmod /mnt/data/pt100-head-demo.ko balance_hv_sides=1 || insmod "$mod"
            else
                echo 'PT100 demo head module checksum mismatch; album printing unavailable'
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
