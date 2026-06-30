#!/bin/bash

# start.sh — runtime
ser -e


if [ ! -f /var/lib/samba/private/sam.ldb  ]; then

  rm -f /etc/samba/smb.conf
  echo "Provisioning domain"
  samba-tool domain provision \
        --domain=DINOINSURE \
        --realm=DINOINSURE.LAN \
        --adminpass=Admin1234! \
        --dns-backend=BIND9_DLZ \
        --server-role=dc \
        --use-rfc2307

  echo "Domain provisioned"

  echo "Importing users"
  ldbadd -H /var/lib/samba/private/sam.ldb /etc/samba/users.ldif

   echo "Importing groups"
  ldbadd -H /var/lib/samba/private/sam.ldb /etc/samba/groups.ldif

else
    echo "Already provisioned, starting Samba"
fi

samba

tail -f /dev/null