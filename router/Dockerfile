FROM ubuntu:latest

RUN apt update && apt install -y \
    iproute2 \
    openssh-server \
    nano

COPY start.sh /start.sh

RUN chmod +x /start.sh

CMD ["/start.sh"]
