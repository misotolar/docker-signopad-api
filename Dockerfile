FROM ubuntu:jammy

LABEL org.opencontainers.image.url="https://github.com/misotolar/docker-signopad-server"
LABEL org.opencontainers.image.description="signotec signoPAD-API/Web server image"
LABEL org.opencontainers.image.authors="Michal Sotolar <michal@sotolar.com>"

ENV SIGNOPAD_VERSION=3.4.1
ARG SIGNOPAD_SHA256=1a31be8ab17142bb89b5be5b702be37e5b09d80d5cd823fd79eb798f91f88107
ARG SIGNOPAD_URL=https://downloads.signotec.com/signoPAD-API_Web/signoPAD-API_Web_Linux_$SIGNOPAD_VERSION.zip

ENV STPADSERVER_ADDRESS=127.0.0.1
ENV STPADSERVER_PORT=49494

ENV DEBIAN_FRONTEND=noninteractive
ENV APT_KEY_DONT_WARN_ON_DANGEROUS_USAGE=DontWarn
ENV LD_LIBRARY_PATH=/usr/local/STPadServer:/usr/lib:/lib

WORKDIR /usr/local/STPadServer

RUN set -ex; \
    apt-get update -y; \
    apt-get upgrade -y; \
    apt-get install -y \
        bash \
        ca-certificates \
        curl \
        unzip \
        \
        libboost-system1.74.0 \
        libboost-thread1.74.0 \
        libboost-locale1.74.0 \
        libjpeg-turbo8 \
        libpangocairo-1.0-0 \
        libpng16-16 \
        libtiff5 \
        libusb-1.0-0 \
    ; \
    curl -fsSL -o /tmp/STPadServer.zip $SIGNOPAD_URL; \
    echo "$SIGNOPAD_SHA256 */tmp/STPadServer.zip" | sha256sum -c -; \
    unzip /tmp/STPadServer.zip -d /tmp/STPadServer; \
    cp -R /tmp/STPadServer/signoPAD-API_Web_Linux_$SIGNOPAD_VERSION/STPadServer/Resources /usr/local/STPadServer; \
	cp -R /tmp/STPadServer/signoPAD-API_Web_Linux_$SIGNOPAD_VERSION/STPadServer/STPadServer /usr/local/STPadServer; \
	cp -R /tmp/STPadServer/signoPAD-API_Web_Linux_$SIGNOPAD_VERSION/STPadServer/STPad.ini /usr/local/STPadServer; \
	cp -R /tmp/STPadServer/signoPAD-API_Web_Linux_$SIGNOPAD_VERSION/STPadServer/*.so /usr/local/STPadServer; \
    chmod 755 /usr/local/STPadServer/STPadServer; \
    apt-get remove --purge -y \
        ca-certificates \
        curl \
        unzip \
    ; \
    apt-get autoremove --purge -y; \
    apt-get clean autoclean -y; \
    rm -rf \
        /var/lib/apt/lists/* \
        /var/tmp/* \
        /tmp/*

COPY resources/entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["entrypoint.sh"]
CMD ["/usr/local/STPadServer/STPadServer"]
