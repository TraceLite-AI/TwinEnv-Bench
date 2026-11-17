FROM python:3.14-slim-bookworm AS py314
FROM envbench-base:1
COPY --from=py314 /usr/local/ /usr/local/
RUN ldconfig && python3 -V
