# LibreOffice without its window, at one version, to compare with.
# Build: docker build -t formulas-libreoffice scripts/libreoffice
FROM debian:13.2-slim

ARG VERSION=26.8.4.1
ARG TARGETARCH

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl libcairo2 libcups2t64 libdbus-1-3 libfontconfig1 \
        libglib2.0-0t64 libnspr4 libnss3 libx11-6 libx11-xcb1 libxext6 \
        libxinerama1 libxml2 libxrandr2 libxrender1 libxslt1.1 \
    && rm -rf /var/lib/apt/lists/*

# The stable mirrors omit the build number. Check the same hash from either site.
RUN set -e; \
    case "$TARGETARCH" in \
        arm64) folder=aarch64; machine=aarch64; \
            hash=8e9b795a09cd27ada8c588e2427485b6fa69d2bd672a733f0811e798b949bc86 ;; \
        *) folder=x86_64; machine=x86-64; \
            hash=85f94dd96f82406b84270e3818666ef3a906a5963105fcf4c8e7724d3e6bff75 ;; \
    esac; \
    site="https://downloadarchive.documentfoundation.org/libreoffice/old/${VERSION}/deb/${folder}"; \
    release="${VERSION%.*}"; \
    mirror="https://download.documentfoundation.org/libreoffice/stable/${release}/deb/${folder}"; \
    mkdir /tmp/office; cd /tmp/office; \
    curl -fsSL -o office.tar.gz "$site/LibreOffice_${VERSION}_Linux_${machine}_deb.tar.gz" || \
        curl -fsSL --retry 3 -o office.tar.gz "$mirror/LibreOffice_${release}_Linux_${machine}_deb.tar.gz"; \
    echo "$hash  office.tar.gz" | sha256sum -c -; \
    tar xzf office.tar.gz --strip-components=1; \
    dpkg -i DEBS/*.deb; \
    ln -s /opt/libreoffice*/program/soffice /usr/local/bin/soffice; \
    cd /; rm -rf /tmp/office

# Any user can run it: the profile is new each time.
ENV HOME=/tmp
ENTRYPOINT ["soffice", "-env:UserInstallation=file:///tmp/profile", "--headless", "--norestore"]
