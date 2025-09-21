# syntax=docker/dockerfile:1.5

FROM clojure:temurin-24-lein-noble AS BASE

ARG GRAAL_VERSION=25.0.0
ARG TARGETARCH
ARG CLJ_KONDO_STATIC=
ARG CLJ_KONDO_MUSL=

ENV CLJ_KONDO_STATIC=$CLJ_KONDO_STATIC
ENV CLJ_KONDO_MUSL=$CLJ_KONDO_MUSL

# install deps
RUN apt-get update && \
    apt-get install --no-install-recommends -yy curl unzip build-essential zlib1g-dev sudo

WORKDIR /opt

# RUN echo "TARGETARCH=$TARGETARCH"

# pilih GraalVM sesuai arsitektur
RUN case "$TARGETARCH" in \
      amd64)  ARCH=x64 ;; \
      arm64)  ARCH=aarch64 ;; \
      *) echo "Unsupported arch: $TARGETARCH" && exit 1 ;; \
    esac && \
    curl -sLO https://github.com/graalvm/graalvm-ce-builds/releases/download/jdk-${GRAAL_VERSION}/graalvm-community-jdk-${GRAAL_VERSION}_linux-${ARCH}_bin.tar.gz && \
    tar -xzf graalvm-community-jdk-${GRAAL_VERSION}_linux-${ARCH}_bin.tar.gz

# set env graalvm
ENV GRAALVM_HOME="/opt/graalvm-community-openjdk-25+37.1"
ENV JAVA_HOME="/opt/graalvm-community-openjdk-25+37.1/bin"
ENV PATH="$JAVA_HOME:$PATH"

COPY . .

RUN ./script/setup-musl
RUN ./script/compile

# ---------------- final stage ----------------
FROM ubuntu:22.04

RUN mkdir -p /usr/local/bin
COPY --from=BASE /opt/clj-kondo /usr/local/bin/clj-kondo

CMD ["clj-kondo"]
