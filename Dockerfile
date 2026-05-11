# Python/PyROOT analysis container.
#
# This Dockerfile is intentionally at repository root so a simple CI system can
# build a useful default image with `docker build -f Dockerfile .`.
#
# The ROOT base image is pinned to an explicit ROOT/OS tag. For production
# analysis preservation, prefer pinning this further to an image digest.
ARG ROOT_IMAGE=rootproject/root:6.32.04-ubuntu24.04
FROM ${ROOT_IMAGE} AS runtime

LABEL org.opencontainers.image.title="JLab ROOT Python Analysis Workshop"
LABEL org.opencontainers.image.description="PyROOT CLI example driven by YAML/JSON configuration"
LABEL org.opencontainers.image.source="https://example.invalid/replace-with-your-repo"

USER root

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# The rootproject/root Ubuntu image includes Python but not pip.  On Ubuntu 24.04
# we avoid installing into the externally-managed system Python and instead use a
# virtual environment that can still see the ROOT/PyROOT site packages.
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      git \
      python3-venv \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/jlab-root-analysis

COPY python-pyroot/pyproject.toml ./python-pyroot/pyproject.toml
COPY python-pyroot/README.md ./python-pyroot/README.md
COPY python-pyroot/src/ ./python-pyroot/src/

RUN python3 -m venv --system-site-packages "${VIRTUAL_ENV}" \
 && python -m pip install --no-cache-dir --upgrade pip setuptools wheel \
 && python -m pip install --no-cache-dir ./python-pyroot \
 && python -c 'import ROOT; print("Validated PyROOT import from:", ROOT.__file__)'

# Use UID/GID 1000 by default so local Docker/Podman writes usually match the
# first host user. On Apptainer, the host user mapping normally takes precedence.
RUN set -eux; \
    if ! getent group 1000 >/dev/null; then groupadd --gid 1000 analysis; fi; \
    if ! getent passwd 1000 >/dev/null; then useradd --create-home --uid 1000 --gid 1000 --shell /bin/bash analysis; fi; \
    mkdir -p /work; \
    chown -R 1000:1000 /work

USER 1000:1000
WORKDIR /work

ENTRYPOINT ["analyze-root"]
CMD ["--help"]
