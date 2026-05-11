# Container theory notes

## Image versus container

An image is a packaged filesystem and runtime metadata.

A container is a running process or process tree created from that image with additional runtime configuration.

```text
image + runtime options + host kernel = running container
```

## Layers

A container image is commonly represented as a stack of content-addressed filesystem layers plus configuration metadata.

Example conceptual stack:

```text
analysis image
├── layer sha256:dddd... analysis code
├── layer sha256:cccc... Python packages / compiled executable
├── layer sha256:bbbb... ROOT and system dependencies
├── layer sha256:aaaa... base operating system
└── config sha256:eeee... env, entrypoint, labels, working directory
```

Every build instruction that changes the filesystem usually creates another layer.

## Tags and digests

A tag is a human-facing name:

```text
root-python-analysis:v1.0.0
root-python-analysis:sha-<commit>
```

A digest is a content-addressed identity:

```text
root-python-analysis@sha256:...
```

For teaching, tags are easier. For provenance, digests are stronger.

## Build-time versus run-time

Build-time examples:

```Dockerfile
FROM rootproject/root:6.32.04-ubuntu24.04
RUN apt-get update && apt-get install -y cmake
COPY . /src
RUN cmake -S /src -B /src/build && cmake --build /src/build
```

Run-time examples:

```bash
docker run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  root-cpp-analysis:dev \
  --config /configs/example.json
```

The image contains the tools. The runtime provides the data, configuration, and execution context.

## Ephemerality

A container filesystem is usually disposable. That is good for reproducibility and cleanup.

But scientific workflows often intentionally connect containers to persistent state:

- bind-mounted input data;
- bind-mounted output directories;
- network calibration services;
- mounted credentials;
- GPU devices;
- shared filesystems;
- batch scheduler environment variables.

Each of those needs to be understood and, when relevant, recorded.

## Containers versus virtual machines

| Feature | Container | Virtual machine |
|---|---|---|
| Kernel | Shared with host | Guest kernel |
| Size | Smaller | Larger |
| Startup | Fast | Slower |
| Isolation | Process/filesystem isolation | Stronger machine isolation |
| HPC fit | Common | Less common for per-job execution |

Containers are excellent for packaging user-space scientific environments. They are not full machine snapshots.
