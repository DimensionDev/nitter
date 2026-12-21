FROM nimlang/nim:2.4.4 AS nim
LABEL maintainer="setenforce@protonmail.com"

RUN apt-get update \
    && apt-get install -y --no-install-recommends libsass-dev libpcre3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src/nitter

COPY nitter.nimble .
RUN nimble install -y --depsOnly

COPY . .
RUN nimble build -d:danger -d:strip --mm:refc \
    && nimble scss \
    && nimble md

FROM debian:bookworm-slim
WORKDIR /src/
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpcre3 ca-certificates openssl \
    && rm -rf /var/lib/apt/lists/*
COPY --from=nim /src/nitter/nitter ./
COPY --from=nim /src/nitter/nitter.example.conf ./nitter.conf
COPY --from=nim /src/nitter/public ./public
EXPOSE 8080
RUN useradd --uid 1000 --home-dir /src --shell /usr/sbin/nologin nitter
USER nitter
CMD ./nitter
