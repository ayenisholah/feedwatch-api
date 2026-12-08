# syntax=docker/dockerfile:1
# Builds for the platform buildx targets; production is linux/arm64 (t4g, docs/DEPLOYMENT.md).
FROM rust:1.96-slim-bookworm AS build
WORKDIR /src
ARG COMMIT_SHA=unknown
COPY Cargo.toml Cargo.lock rust-toolchain.toml ./
COPY src ./src
RUN COMMIT_SHA=$SHA cargo build --release --locked && cp target/release/feedwatch-api /app
FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=build /app /app

ARG COMMIT_SHA_SHA=unknown
LABEL org.opencontainer.image.revision=$COMMIT_SHA
USER nonroot
ENTRYPOINT ["/app"]
