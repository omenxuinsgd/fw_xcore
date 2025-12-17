####!/bin/bash
wan_if=eth0
ap_if=wlan0
RES=`ifconfig | grep ppp0|grep -v grep | wc -l`
if [ "$RES" -ge "1" ]
then
	wan_if=ppp0
fi
if [ $1 == "eth0" ]
  then 
	wan_if=eth0
	elif [ $1 == "ppp0" ]
  then 
	wan_if=ppp0
fi
echo 1 > /proc/sys/net/ipv4/ip_forward
#echo 1 > /proc/sys/net/ipv4/conf/$wan_if/proxy_arp
iptables -t filter -D FORWARD -i $ap_if -p tcp -m state --state INVALID -j DROP
iptables -t filter -A FORWARD -i $ap_if -p tcp -m state --state INVALID -j DROP
iptables -t nat -D POSTROUTING 1
iptables -t nat -A POSTROUTING -o $wan_if -j MASQUERADE
