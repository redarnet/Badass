FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && \
    apt install -y iproute2 iputils-ping frr busybox && \
    apt clean

RUN sed -i 's/bgpd=no/bgpd=yes/' /etc/frr/daemons && \
    sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons && \
    sed -i 's/isisd=no/isisd=yes/' /etc/frr/daemons && \
    sed -i 's/zebra=no/zebra=yes/' /etc/frr/daemons

# Copie le script startup
COPY startup.sh /root/startup.sh
RUN chmod +x /root/startup.sh

# Lance le script en arrière-plan puis ouvre le bash
CMD ["/bin/bash", "-c", "/root/startup.sh & exec /bin/bash"]

