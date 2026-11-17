# Image for running the supplementary tasks (tasks/supp). One container per run; never reuse one.
FROM python:3.12-slim-bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends bash ca-certificates coreutils curl file findutils gawk git grep procps sed tzdata util-linux \
 && rm -rf /var/lib/apt/lists/*

# the unprivileged account some cells run the agent and the verifier under
RUN useradd --create-home --shell /bin/bash agent

ENV LANG=C.UTF-8
# results are mounted below /root, which the unprivileged account cannot enter
RUN mkdir -p /workspace /opt/stage && chmod 700 /root
WORKDIR /
