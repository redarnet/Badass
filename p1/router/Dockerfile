FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        iproute2 \
        iputils-ping \
        frr \
        frr-pythontools \
        busybox && \
    sed -i 's/bgpd=no/bgpd=yes/' /etc/frr/daemons && \
    sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons && \
    sed -i 's/isisd=no/isisd=yes/' /etc/frr/daemons && \
    sed -i 's/zebra=no/zebra=yes/' /etc/frr/daemons && \
    # Changer les droits sur /etc/frr
    chown -R frr:frr /etc/frr && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /usr/share/doc/frr/* /usr/share/man/*

COPY frr.conf /etc/frr/frr.conf
COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]
