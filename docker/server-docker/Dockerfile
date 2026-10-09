FROM ubuntu:24.04

ARG VERSION

LABEL name="DBmarlin Server" \
      vendor="DBmarlin" \
      version="${VERSION}" \
      release="1" \
      url="https://www.dbmarlin.com" \
      summary="DBmarlin server" \
      description="DBmarlin server running inside a container"

ENV LANG=en_US.utf8

WORKDIR /opt/

RUN mkdir /dbmarlin-install
RUN mkdir /opt/dbmarlin
RUN useradd dbmarlin
# Update and install in one layer so a stale/empty cached apt index is never reused,
# and fail the update outright if any mirror can't be reached (apt otherwise exits 0)
RUN apt-get -o Acquire::Retries=3 update --error-on=any && \
    apt-get install -y curl inetutils-tools locales iputils-ping net-tools apache2-utils openssl vim

RUN curl https://download.dbmarlin.com/dbmarlin-Linux-x64-$VERSION.tar.gz --output dbmarlin-Linux-x64-$VERSION.tar.gz
RUN tar -xzvf dbmarlin-Linux-x64-$VERSION.tar.gz -C /dbmarlin-install/

COPY start-and-tail.sh /opt/dbmarlin/start-and-tail.sh
COPY start-and-tail.sh /dbmarlin-install/dbmarlin/start-and-tail.sh

RUN chown -R dbmarlin:dbmarlin /dbmarlin-install
RUN chown -R dbmarlin:dbmarlin /opt/dbmarlin

RUN chmod 777 -R /dbmarlin-install
RUN chmod 777 -R /opt/dbmarlin

# PostgreSQL refuses to start if its data directory is group-writable or world-accessible
RUN find /dbmarlin-install /opt/dbmarlin -type d \( -path '*/postgresql/data' -o -path '*/postgresql/*/data' \) -exec chmod 750 {} +

RUN rm dbmarlin-Linux-x64-$VERSION.tar.gz

RUN ls /usr/share/i18n/locales

# Set the locale
RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && \
    locale-gen
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

USER dbmarlin
WORKDIR /opt/dbmarlin

EXPOSE 9090

# Startup DBmarlin and tail logs
ENTRYPOINT ["/bin/bash", "-c"]
CMD ["/opt/dbmarlin/start-and-tail.sh"]
