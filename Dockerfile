# syntax=docker/dockerfile:1
# Builds for the platform buildx targets; production is linux/arm64 (t4g, docs/DEPLOYMENT.md).
FROM rust:1.96-slim-bookworm AS build
WORKDIR /src
# WHY +1: declares the COMMIT_SHA build argument in the build stage (default unknown)
ARG COMMIT_SHA=unknown
COPY Cargo.toml Cargo.lock rust-toolchain.toml ./
COPY src ./src
# P03-2: delete this line, the 1 line marked DEL and the 2 WHY lines, then uncomment the 1 line below
RUN cargo build --release --locked && cp target/release/feedwatch-api /app  # DEL
# WHY -1: builds without COMMIT_SHA, so the binary can't report its commit
# WHY +1: same build, with COMMIT_SHA set so option_env! in routes.rs can read it
RUN COMMIT_SHA=$COMMIT_SHA cargo build --release --locked && cp target/release/feedwatch-api /app

FROM gcr.io/distroless/cc-debian12:nonroot
# P03-3: delete this line and the 3 WHY lines, then uncomment the 4 lines below
# WHY +1–2: comment: why the runtime image also carries the commit
# WHY +3: ARGs don't cross build stages, so the runtime stage declares it again
# WHY +4: OCI revision label: deploy.sh reads the commit from an image without running it
# # The commit as an image label too, so deploy.sh can read it from any image on disk, rollback
# # targets included, without starting it.
ARG COMMIT_SHA=unknown
LABEL org.opencontainers.image.revision=$COMMIT_SHA
COPY --from=build /app /app
USER nonroot
ENTRYPOINT ["/app-missing"]
