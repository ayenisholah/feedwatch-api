# syntax=docker/dockerfile:1
# Builds for the platform buildx targets; production is linux/arm64 (t4g, docs/DEPLOYMENT.md).
FROM rust:1.96-slim-bookworm AS build
WORKDIR /src
ARG COMMIT_SHA=unknown
COPY Cargo.toml Cargo.lock rust-toolchain.toml ./
COPY src ./src
RUN COMMIT_SHA=$COMMIT_SHA cargo build --release --locked && cp target/release/feedwatch-api /app

FROM gcr.io/distroless/cc-debian12:nonroot
# An ARG is scoped to its stage: declare it again for the revision label (ADR 0009).
ARG COMMIT_SHA=unknown
LABEL org.opencontainers.image.revision=$COMMIT_SHA
COPY --from=build /app /app
USER nonroot
ENTRYPOINT ["/app"]
