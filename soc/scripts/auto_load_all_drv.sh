#!/bin/sh
insmod /soc/ko/ax_sys.ko proc_family=28
insmod /soc/ko/ax_isp.ko &
insmod /soc/ko/ax_uirq.ko &
insmod /soc/ko/ax_venc.ko &
insmod /soc/ko/ax_jpegenc.ko
insmod /soc/ko/ax_dpu.ko
insmod /soc/ko/ax_jpegdec.ko &
insmod /soc/ko/ax_vdec.ko &
insmod /soc/ko/ax_npu_monitor.ko &
insmod /soc/ko/ax_cmm.ko cmmpool=anonymous,0,0x450000000,3800M
insmod /soc/ko/ax_vdsp.ko &
insmod /soc/ko/ax_audio.ko &
insmod /soc/ko/ax_pool.ko &
#insmod /soc/ko/uio_pdrv_genirq.ko of_id=generic-uio
insmod /soc/ko/tmel_drive.ko
echo 1 > /proc/ax_npu/enable
if [ -e /soc/opt.tar.gz ]
then
umount -l /opt
mkfs.ext4 -F /dev/mmcblk0p6
mount /dev/mmcblk0p6 /opt
tar -zxvf /soc/opt.tar.gz -C /opt/
mv /soc/opt.tar.gz /soc/opt.tar.gz-bk
sleep 1
#reboot
mount /dev/mmcblk0p6 /opt
fi
#start all proram
cd /opt/ko/
insmod usbnet.ko
insmod cdc_ether.ko
#rm -rf /mnt/sdcard
mkdir -p /mnt/sdcard
cd /opt/ipnc/
./start.sh &

exit 0
