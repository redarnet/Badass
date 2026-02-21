FROM alpine:3.19

RUN apk update && \
    apk add --no-cache \
        busybox-extras \
        iproute2 \
        iputils

CMD ["/bin/sh"]
