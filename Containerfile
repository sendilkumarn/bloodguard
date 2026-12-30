# syntax=docker/dockerfile:1

FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    clang-16 \
    curl \
    git \
    lld-16 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://blood-lang.org/install.sh | sh
ENV PATH="/root/.blood/bin:/usr/lib/llvm-16/bin:${PATH}"

WORKDIR /src
COPY package.blood package.lock blood-lint.json ./
COPY src ./src

RUN blood check && blood test && blood build --release -o /usr/local/bin/bloodguard

FROM debian:bookworm-slim AS runtime

LABEL org.opencontainers.image.title="bloodguard" \
      org.opencontainers.image.description="Catches common dangerous actions by coding agents before they run" \
      org.opencontainers.image.url="https://github.com/sendilkumarn/bloodguard" \
      org.opencontainers.image.source="https://github.com/sendilkumarn/bloodguard" \
      org.opencontainers.image.licenses="Apache-2.0"

COPY --from=builder /usr/local/bin/bloodguard /usr/local/bin/bloodguard
COPY LICENSE /usr/share/licenses/bloodguard/LICENSE

ENTRYPOINT ["/usr/local/bin/bloodguard"]
CMD ["--help"]
