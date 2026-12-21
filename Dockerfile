# kubectl: keep within one minor version of the cluster.
FROM registry.k8s.io/kubectl:v1.38.0@sha256:7e9c684fa950b451d3e0a1a70f58ed5896873280819abdf83987bddbac65e9c5 AS kubectl

FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd

# upgrade: security fixes newer than the base image.
# ca-certificates and curl first: adding the Microsoft repo needs both.
RUN apt-get update \
 && apt-get upgrade -y \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && . /etc/os-release \
 && curl -fsSL "https://packages.microsoft.com/config/${ID}/${VERSION_ID}/packages-microsoft-prod.deb" -o /tmp/ms.deb \
 && dpkg -i /tmp/ms.deb \
 && rm /tmp/ms.deb \
 && apt-get update \
 && ACCEPT_EULA=Y apt-get install -y --no-install-recommends \
    bind9-dnsutils \
    gpg \
    iperf3 \
    iproute2 \
    iputils-ping \
    jq \
    mssql-tools18 \
    mtr-tiny \
    netcat-traditional \
    nmap \
    openssl \
    postgresql-client \
    rsync \
    speedtest-cli \
    tcpdump \
    telnet \
    traceroute \
    vim \
    wget \
    whois \
 && rm -rf /var/lib/apt/lists/*

COPY --from=kubectl /bin/kubectl /usr/local/bin/kubectl

# ENV instead of .bashrc, so `kubectl exec pod -- sqlcmd` finds it too.
ENV PATH="${PATH}:/opt/mssql-tools18/bin"

CMD ["/bin/bash"]
