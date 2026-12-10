# syntax=docker/dockerfile:1
# Builds for the platform buildx targets; production is linux/arm64 (t4g, docs/DEPLOYMENT.md).
FROM rust:1.96-slim-bookworm AS build
WORKDIR /src
ARG COMMIT_SHA=unknown
COPY Cargo.toml Cargo.lock rust-toolchain.toml ./
COPY src ./src
RUN COMMIT_SHA=$COMMIT_SHA build --release --locked && cp target/release/feedwatch-api /app

ARG COMMIT_SHA=unknown
LABEL org.opencontainerss.image.revision=$COMMIT_SHA
FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=build /app /app
USER nonroot
ENTRYPOINT ["/app"]
