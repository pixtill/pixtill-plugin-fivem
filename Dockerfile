FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        lua5.4 liblua5.4-dev luarocks build-essential ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN luarocks --lua-version=5.4 install busted \
    && luarocks --lua-version=5.4 install luacov

WORKDIR /app

CMD ["busted"]
