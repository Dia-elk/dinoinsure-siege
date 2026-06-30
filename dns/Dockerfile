FROM ubuntu:22.04

RUN apt update && apt install -y \
    bind9 \
    bind9utils \
    iproute2 \
    nano

COPY named.conf.options /etc/bind/named.conf.options
COPY named.conf.local /etc/bind/named.conf.local
COPY db.dinoinsure.lan /etc/bind/db.dinoinsure.lan

COPY start.sh /start.sh

RUN chmod +x /start.sh

CMD ["/start.sh"]