FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && \
    apt install -y \
        iproute2 \
        iputils-ping \
        frr \
        frr-pythontools \
        busybox && \
    apt clean

RUN sed -i 's/bgpd=no/bgpd=yes/' /etc/frr/daemons && \
    sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons && \
    sed -i 's/isisd=no/isisd=yes/' /etc/frr/daemons && \
    sed -i 's/zebra=no/zebra=yes/' /etc/frr/daemons


RUN chown -R frr:frr /etc/frr

COPY frr.conf /etc/frr/frr.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]

