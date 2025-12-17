#!/bin/sh
startTime=`date +"%Y-%m-%d %H:%M:%S"`
echo "run.sh start: $startTime" >>/opt/ipnc/ai/run_log.txt
killall hostapd
killall cloud_save
killall dhcpd
killall MMKit
killall MHttpd
killall ai_modbus
killall ai_plus
killall aplayer
#exit
CUR_PATH=`pwd`
export LD_LIBRARY_PATH=/usr/local/lib:/opt/lib:$CUR_PATH/lib:$CUR_PATH/lib/3rd_lib:$CUR_PATH/ax_sdk/lib:$LD_LIBRARY_PATH
export HASPUSER_PREFIX=/mnt/system/auth
cd ./bin/
#ulimit -c unlimited
./ai_main -config_json_path=../data/config/config.json &
/usr/local/bin/tinymix set -D 1 10 30 30 &