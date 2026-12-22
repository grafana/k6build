# Image generated on 2026-12-19
ARG GO_IMAGE=golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa
FROM ${GO_IMAGE} AS builder

WORKDIR /build

COPY . .

ARG GOFLAGS="-ldflags=-w -ldflags=-s"
RUN CGO_ENABLED=0 go build -o k6build -trimpath ./cmd/k6build/main.go

# k6build server requires golang toolchain and git. CGO builds also need a C compiler, which this image lacks.
FROM ${GO_IMAGE}

RUN apk upgrade --no-cache && apk add --no-cache git

RUN addgroup -g 1000 k6build && \
    adduser -u 1000 -G k6build -h /home/k6build -s /bin/sh -D k6build

COPY --from=builder /build/k6build /usr/local/bin/

WORKDIR /home/k6build

USER k6build

ENTRYPOINT ["/usr/local/bin/k6build"]
