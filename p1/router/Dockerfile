FROM frrouting/frr:latest

ENV DAEMONS="zebra bgpd ospfd isisd"
COPY ./daemons.conf /etc/frr/daemons

RUN touch /etc/frr/vtysh.conf

RUN chown frr:frr /etc/frr/daemons



