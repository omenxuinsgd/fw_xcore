if [ -e /opt/ipnc/needreset ]
then
rm -f /opt/ipnc/needreset
killall watchdog
killall ai_main
killall MHttpd
killall MMKit
cp -f /opt/ipnc/mhttpd/db-bk.sql /opt/ipnc/mhttpd/db.sql
rm /mnt/sdcard/ipnc/* -rf
fi
reboot
exit
cd /opt/ipnc/mhttpd/
#rm lua www -rf
tar -zxvf /tmp/web.tar.gz
cp /tmp/opt.tar.gz /soc/opt.tar.gz-bk
tar -zxvf /tmp/opt.tar.gz -C /opt/
reboot
