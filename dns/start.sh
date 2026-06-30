#!/bin/bash

# start.sh — runtime
set -e

echo "Starting DNS Server ..."

named-checkconf
echo "DNS Config OK"

named-checkzone dinoinsure.lan /etc/bind/db.dinoinsure.lan
echo "DNS Zone OK"

named
echo "Named started"

tail -f /dev/null