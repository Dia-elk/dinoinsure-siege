#!/bin/bash

# start.sh — runtime
set -e

service ssh start

echo "Settings rules"

iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -s 192.168.20.0/24 -j ACCEPT
iptables -A FORWARD -s 192.168.30.0/24 -j ACCEPT
iptables -A FORWARD -s 192.168.40.0/24 -j ACCEPT
iptables -A FORWARD -s 192.168.99.0/24 -j ACCEPT
iptables -A FORWARD -s 192.168.10.0/24 -d 192.168.40.0/24 -j ACCEPT
iptables -P FORWARD DROP

tail -f /dev/null