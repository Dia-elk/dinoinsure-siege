FROM ubuntu:22.04

RUN apt update && apt install -y \
    samba \
    krb5-user \
    winbind \
    iproute2 \
    dnsutils \
    ldb-tools\
    nano

COPY users.ldif /etc/samba/users.ldif
COPY groups.ldif /etc/samba/groups.ldif

COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]