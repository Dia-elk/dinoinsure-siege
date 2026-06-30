FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    iproute2 \
    iputils-ping \
    isc-dhcp-client \
    dnsutils \
    curl \
    nano \
    sssd \
    sssd-ad \
    krb5-user \
    samba-common \
    adcli \
    realmd \
    packagekit  \
    openssh-server \
    openssh-client \
    dbus

COPY krb5.conf /etc/krb5.conf

COPY sssd.conf /etc/sssd/sssd.conf
RUN chmod 600 /etc/sssd/sssd.conf

COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]