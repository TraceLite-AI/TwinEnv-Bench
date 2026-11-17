FROM python:3.12-slim-bookworm
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      locales tzdata git curl ca-certificates jq sqlite3 busybox procps psmisc \
      make gcc libc6-dev e2fsprogs file less patch bc gawk mawk dash \
      openjdk-17-jdk-headless unzip zip xz-utils iproute2 netcat-openbsd \
      faketime sudo strace lsof tinyproxy git-lfs \
    && rm -rf /var/lib/apt/lists/*
RUN for l in "en_US.UTF-8 UTF-8" "de_DE.UTF-8 UTF-8" "tr_TR.UTF-8 UTF-8" "zh_CN.GBK GBK" \
             "zh_CN.UTF-8 UTF-8" "fr_FR.UTF-8 UTF-8" "ja_JP.UTF-8 UTF-8" "en_US ISO-8859-1" \
             "ja_JP.EUC-JP EUC-JP" "ru_RU.KOI8-R KOI8-R" "sv_SE.UTF-8 UTF-8" "lt_LT.UTF-8 UTF-8"; do \
      echo "$l" >> /etc/locale.gen; done && locale-gen
RUN pip install --no-cache-dir pytest requests pyyaml pandas flask
RUN useradd -m -u 1000 -s /bin/bash agent && mkdir -p /workspace /opt/stage
ENV LANG=C.UTF-8 TZ=UTC
WORKDIR /workspace
