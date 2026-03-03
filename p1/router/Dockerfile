FROM frrouting/frr:latest

ENV DAEMONS="zebra bgpd ospfd isisd"
COPY ./daemons.conf /etc/frr/daemons

RUN chown frr:frr /etc/frr/daemons



