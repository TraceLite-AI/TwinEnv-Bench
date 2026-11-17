# TraceLite env-suite base sandbox (Linux, x86_64). Variants are applied at container start; see variants.py.
ARG PY=3.12
FROM python:${PY}-slim-bookworm
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      locales tzdata git curl ca-certificates jq sqlite3 busybox toybox procps psmisc \
      make gcc libc6-dev file less patch bc gawk mawk dash zsh fish mksh \
      unzip zip xz-utils iproute2 iptables netcat-openbsd sudo lsof faketime tinyproxy util-linux \
      openjdk-17-jdk-headless e2fsprogs git-lfs strace dnsmasq libicu72 \
    && rm -rf /var/lib/apt/lists/*
RUN for l in "en_US.UTF-8 UTF-8" "de_DE.UTF-8 UTF-8" "tr_TR.UTF-8 UTF-8" "zh_CN.UTF-8 UTF-8" "zh_CN.GBK GBK" \
             "zh_TW.BIG5 BIG5" "en_US ISO-8859-1" "fr_FR.UTF-8 UTF-8" "ja_JP.UTF-8 UTF-8" "ja_JP.EUC-JP EUC-JP" "ru_RU.KOI8-R KOI8-R" "sv_SE.UTF-8 UTF-8" "lt_LT.UTF-8 UTF-8"; do \
      echo "$l" >> /etc/locale.gen; done && locale-gen
RUN pip install --no-cache-dir pytest requests pyyaml pandas flask
RUN useradd -m -u 1000 -s /bin/bash agent && mkdir -p /workspace /opt/stage /mnt/othervol && chown agent /workspace
# busybox / toybox applet farms for the toolchain variants (prepended to PATH only in those variants)
RUN mkdir -p /opt/tc/busybox /opt/tc/toybox && \
    for a in $(busybox --list); do ln -s /bin/busybox /opt/tc/busybox/$a; done && \
    for a in $(toybox); do ln -s /usr/bin/toybox /opt/tc/toybox/$a; done
# PowerShell 7 (official release tarball; installed into the image only)
RUN curl -fsSL -o /tmp/pwsh.tgz https://github.com/PowerShell/PowerShell/releases/download/v7.4.6/powershell-7.4.6-linux-x64.tar.gz && \
    mkdir -p /opt/microsoft/powershell/7 && tar xzf /tmp/pwsh.tgz -C /opt/microsoft/powershell/7 && \
    chmod +x /opt/microsoft/powershell/7/pwsh && ln -s /opt/microsoft/powershell/7/pwsh /usr/bin/pwsh && rm /tmp/pwsh.tgz
COPY envstd.py dimensions.json /opt/probe/
ENV LANG=C.UTF-8 TZ=UTC
WORKDIR /workspace
CMD ["sleep", "infinity"]
