# The published tlemane/kmindex images link kmindex against the distro spdlog,
# which is built with a different fmt than the one kmindex uses. kmindex-server
# then aborts at logger setup with:
#   terminate called after throwing an instance of 'fmt::v9::format_error'
#     what():  argument not found
# Building from the release sources without libspdlog-dev uses the bundled
# spdlog/fmt pair and works.
FROM ubuntu:jammy

ENV DEBIAN_FRONTEND=noninteractive
ENV KMINDEX_VERSION=v0.6.1
ENV CMAKE_VERSION=3.26.4

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates wget git make gcc g++ \
       zlib1g zlib1g-dev libbz2-dev libboost-all-dev bzip2 lbzip2 xxhash \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt

RUN wget -q https://github.com/Kitware/CMake/releases/download/v${CMAKE_VERSION}/cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz \
    && tar -xzf cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz \
    && rm cmake-${CMAKE_VERSION}-linux-x86_64.tar.gz

RUN mkdir kmindex \
    && cd kmindex \
    && wget -q https://github.com/tlemane/kmindex/releases/download/${KMINDEX_VERSION}/kmindex-${KMINDEX_VERSION}-sources.tar.gz \
    && tar -xzf kmindex-${KMINDEX_VERSION}-sources.tar.gz \
    && rm -rf build && mkdir build && cd build \
    && /opt/cmake-${CMAKE_VERSION}-linux-x86_64/bin/cmake .. \
       -DCMAKE_BUILD_TYPE=Release \
       -DPORTABLE_BUILD=ON \
       -DWITH_TESTS=OFF \
       -DCMAKE_INSTALL_PREFIX=/usr/local \
    && make -j"$(nproc)" \
    && make install \
    && cd /opt && rm -rf /opt/kmindex /opt/cmake-${CMAKE_VERSION}-linux-x86_64

WORKDIR /tmp

ENTRYPOINT ["kmindex-server"]
