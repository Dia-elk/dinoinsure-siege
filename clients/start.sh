#!/bin/bash

# start.sh — runtime
ip route del default 2>/dev/null || true

dhclient eth0

echo "nameserver 192.168.40.20" > /etc/resolv.conf

sleep 15
echo "$AD_PASSWORD" | adcli join dinoinsure.lan \
    --login-user="$AD_USER" \
    --stdin-password \
    --verbose

ssh-keygen -A
service ssh start

service sssd start

tail -f /dev/null