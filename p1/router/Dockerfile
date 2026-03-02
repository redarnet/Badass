FROM frrouting/frr:latest

ENV DAEMONS="zebra bgpd ospfd isisd"
COPY ./daemons.conf /etc/frr/daemons

COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]



