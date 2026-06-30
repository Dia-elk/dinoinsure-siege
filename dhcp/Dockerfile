FROM ubuntu:latest

RUN apt update && apt install -y \
    iproute2 \
    isc-dhcp-server \
    nano

RUN mkdir -p /var/lib/dhcp && \
    touch /var/lib/dhcp/dhcpd.leases

COPY dhcpd.conf /etc/dhcp/dhcpd.conf

COPY start.sh /start.sh

RUN chmod +x /start.sh

CMD ["/start.sh"]
