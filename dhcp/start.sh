#!/bin/bash

# start.sh — runtime
dhcpd -f -cf /etc/dhcp/dhcpd.conf

tail -f /dev/null