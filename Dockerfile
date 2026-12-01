FROM alpine:3.8
LABEL maintainer="Stille <stille@ioiox.com>"

ARG VERSION
ENV VERSION=${VERSION}
ENV TZ=Asia/Shanghai
WORKDIR /

RUN apk add --no-cache tzdata \
    && ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime \
    && echo ${TZ} > /etc/timezone

RUN if [ -z "${VERSION}" ]; then \
        VERSION=$(wget -qO- https://api.github.com/repos/fatedier/frp/releases/latest | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1); \
        VERSION=${VERSION#v}; \
    fi \
    && if [ -z "${VERSION}" ]; then echo "Failed to detect frp version" >&2; exit 1; fi \
    && echo "Building frpc ${VERSION}" \
    && if [ "$(uname -m)" = "x86_64" ]; then PLATFORM=amd64; \
       elif [ "$(uname -m)" = "aarch64" ]; then PLATFORM=arm64; \
       elif [ "$(uname -m)" = "armv7" ]; then PLATFORM=arm; \
       elif [ "$(uname -m)" = "armv7l" ]; then PLATFORM=arm; \
       elif [ "$(uname -m)" = "armhf" ]; then PLATFORM=arm; fi \
    && wget --no-check-certificate "https://github.com/fatedier/frp/releases/download/v${VERSION}/frp_${VERSION}_linux_${PLATFORM}.tar.gz" \
    && tar xzf frp_${VERSION}_linux_${PLATFORM}.tar.gz \
    && cd frp_${VERSION}_linux_${PLATFORM} \
    && mkdir /frp \
    && mv frpc frpc.toml /frp \
    && cd .. \
    && rm -rf *.tar.gz frp_${VERSION}_linux_${PLATFORM}

VOLUME /frp

CMD /frp/frpc -c /frp/frpc.toml
