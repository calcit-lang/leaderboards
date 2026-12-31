FROM rust:1-slim-trixie AS calcit-builder
ARG CALCIT_VERSION=0.81.0
RUN case "$(uname -m)" in \
      aarch64) asset="calcit-linux-aarch64" ;; \
      x86_64)  asset="calcit" ;; \
      *)       asset="" ;; \
    esac; \
    if [ -n "$asset" ]; then \
      apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
      && curl -fsSL "https://github.com/calcit-lang/calcit/releases/download/$CALCIT_VERSION/$asset" -o /usr/local/cargo/bin/calcit \
      && chmod +x /usr/local/cargo/bin/calcit \
      && rm -rf /var/lib/apt/lists/*; \
    else \
      cargo install calcit --version "$CALCIT_VERSION" --locked; \
    fi

FROM debian:trixie-slim AS wasmtime
ARG WASMTIME_VERSION=v50.0.0
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
 && mkdir /opt/wasmtime \
 && curl -fsSL "https://github.com/bytecodealliance/wasmtime/releases/download/$WASMTIME_VERSION/wasmtime-$WASMTIME_VERSION-$(uname -m)-linux.tar.xz" \
    | tar -xJ --strip-components=1 -C /opt/wasmtime \
 && test -x /opt/wasmtime/wasmtime \
 && apt-get purge -y --auto-remove ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*

FROM debian:trixie-slim AS wasi-dev
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git \
 && rm -rf /var/lib/apt/lists/*
COPY --from=calcit-builder /usr/local/cargo/bin/calcit /usr/local/bin/calcit
COPY --from=wasmtime /opt/wasmtime/wasmtime /opt/wasmtime/wasmtime
ENV PATH=/opt/wasmtime:/usr/local/bin:/usr/bin:/bin

FROM debian:trixie-slim AS wasi-app
COPY --from=wasmtime /opt/wasmtime/wasmtime /opt/wasmtime/wasmtime
ENV PATH=/opt/wasmtime:/usr/local/bin:/usr/bin:/bin
