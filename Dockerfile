FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS builder

ARG SE_TAG=v4.44-9807-rtm
ARG SE_DATE=2025.04.16
ARG SE_SHA256_AMD64=e423e7f94a9f1f97a77b6dd425ba54505f69978964ff97843c90cc619fb70599
ARG SE_SHA256_ARM64=9ca568a8fc62e166370d3988c592830665a51b4d1a3874e9cb80e45c51083eae

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
WORKDIR /build

RUN apt-get update && \
  apt-get install -y --no-install-recommends ca-certificates curl gcc libc6-dev make

RUN case "$(dpkg --print-architecture)" in \
    amd64) platform=x64; sha256="${SE_SHA256_AMD64}" ;; \
    arm64) platform=arm64; sha256="${SE_SHA256_ARM64}" ;; \
    *) echo "unsupported architecture" >&2; exit 1 ;; \
  esac; \
  curl -fsSL --retry 3 -o vpnserver.tar.gz \
    "https://github.com/SoftEtherVPN/SoftEtherVPN_Stable/releases/download/${SE_TAG}/softether-vpnserver-${SE_TAG}-${SE_DATE}-linux-${platform}-64bit.tar.gz"; \
  echo "${sha256}  vpnserver.tar.gz" | sha256sum -c -; \
  tar -xzf vpnserver.tar.gz --strip-components=1

# 既定ターゲットは .install.sh が常に exit 0 を返し、ビルド失敗を検知できないため main を直接呼ぶ
RUN make main


FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd

ENV TZ=Asia/Tokyo

RUN apt-get update && \
  apt-get install -y --no-install-recommends tzdata && \
  rm -rf /var/lib/apt/lists/*

COPY --from=builder /build/vpnserver /build/vpncmd /build/hamcore.se2 /usr/local/lib/softether/
COPY docker-entrypoint.sh /usr/local/bin/

WORKDIR /opt/vpnserver
VOLUME /opt/vpnserver

EXPOSE 443/tcp
EXPOSE 500/udp
EXPOSE 4500/udp

# ポートへ接続すると security_log が汚れるため、LISTEN 状態だけを確認する（01BB = 443, 0A = LISTEN）
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --start-interval=2s \
  CMD ["grep", "-qE", ":01BB [0-9A-F:]+ 0A ", "/proc/net/tcp", "/proc/net/tcp6"]

ENTRYPOINT ["docker-entrypoint.sh"]
