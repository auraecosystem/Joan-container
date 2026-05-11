# JLab Container ROOT Analysis Workshop

A single-repository MVP for a three-hour Jefferson Lab training session on containers for scientific computing.

The repository contains:

- lecture-oriented documentation for container theory, runtime behavior, Docker/Podman/Apptainer, GPU containers, and CI-built analysis environments;
- a Python/PyROOT analysis package driven by YAML or JSON configuration;
- a C++/CMake/ROOT analysis executable driven by JSON configuration;
- Dockerfiles for both analysis paths;
- GitLab CI using a Kaniko template under `.gitlab/ci/`;
- GitHub Actions workflows that publish images to GHCR;
- Slurm/Apptainer examples for HPC-oriented execution;
- small scripts for local build/run demonstrations.

The intended teaching arc is:

1. Build the software into the image.
2. Mount input data and configuration at runtime.
3. Write outputs to a mounted directory.
4. Record image tags/digests, configs, commands, and input identifiers as provenance.
5. Move from manual builds to CI-built release images.

## Repository layout

```text
.
├── Dockerfile                         # Python/PyROOT image, also useful as default image
├── containers/
│   └── cpp/Dockerfile                 # C++/ROOT/CMake multi-stage image
├── python-pyroot/                     # Python package and CLI
├── cpp-root-cmake/                    # C++ ROOT executable
├── configs/                           # Shared YAML/JSON configs
├── data/                              # Place input ROOT files here; generated files ignored
├── output/                            # Analysis output directory; ignored
├── scripts/                           # Local build/run and CI helper scripts
├── slurm/                             # Apptainer/Slurm examples
├── docs/                              # Lecture and lab notes
├── .gitlab-ci.yml
├── .gitlab/ci/                        # GitLab CI variables/templates/jobs
└── .github/workflows/                 # GHCR workflows
```

## Prerequisites for local hands-on

For the local part of the workshop, users should have one of:

- Docker Desktop;
- Podman;
- another OCI-compatible container runtime.

For the HPC-oriented part, users should have access to:

- Apptainer or Singularity-compatible execution;
- Slurm or another batch scheduler;
- a writable working/output directory;
- access to the container registry used for the workshop.


## Base image and Python environment note

Both Dockerfiles use the explicit ROOT base tag:

```bash
rootproject/root:6.32.04-ubuntu24.04
```

The Python image does not assume `pip` is available in the ROOT base image. It installs `python3-venv` and creates `/opt/venv` with `--system-site-packages` so the installed CLI can still import PyROOT.

## Image naming convention

Local defaults:

```bash
root-python-analysis:dev
root-cpp-analysis:dev
```

GitLab defaults:

```bash
codecr.jlab.org/<namespace>/<project>/root-python-analysis:<version-tag-or-sha-tag>
codecr.jlab.org/<namespace>/<project>/root-cpp-analysis:<version-tag-or-sha-tag>
```

GitHub/GHCR defaults:

```bash
ghcr.io/<owner>/<repo>-root-python-analysis:<version-tag-or-sha-tag>
ghcr.io/<owner>/<repo>-root-cpp-analysis:<version-tag-or-sha-tag>
```

## Quick start with Docker or Podman

Use `CONTAINER_RUNTIME=podman` to switch from Docker to Podman.

```bash
export CONTAINER_RUNTIME=docker
./scripts/build-python.sh
./scripts/build-cpp.sh
./scripts/generate-sample-data.sh
./scripts/run-python-analysis.sh
./scripts/run-cpp-analysis.sh
```

The generated outputs appear under `output/`.

## Manual local commands

Build the Python/PyROOT image:

```bash
docker build -t root-python-analysis:dev -f Dockerfile .
```

Build the C++/ROOT image:

```bash
docker build -t root-cpp-analysis:dev -f containers/cpp/Dockerfile .
```

Generate a small toy ROOT file:

```bash
docker run --rm \
  --entrypoint python3 \
  -v "$PWD:/work" \
  -w /work \
  root-python-analysis:dev \
  scripts/generate_sample_root.py --output data/example.root --events 10000
```

Run the Python analysis:

```bash
docker run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  root-python-analysis:dev \
  --config /configs/example.yaml
```

Run the C++ analysis:

```bash
docker run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  root-cpp-analysis:dev \
  --config /configs/example.json
```

## Apptainer example

Pull/build from an OCI registry image:

```bash
apptainer pull root-python-analysis.sif docker://registry.example.org/group/project/root-python-analysis:v1.0.0
```

Run with explicit binds:

```bash
apptainer exec \
  --bind "$PWD/data:/data:ro" \
  --bind "$PWD/configs:/configs:ro" \
  --bind "$PWD/output:/output" \
  root-python-analysis.sif \
  analyze-root --config /configs/example.yaml
```

See `slurm/` for batch examples.

## Important teaching point

The scientific result is not reproduced by the image alone. A useful provenance record should include:

```text
result = code commit
       + container image digest
       + input data identifiers
       + config file
       + runtime command
       + external calibration/service state, if used
       + output artifact metadata
```

## Suggested use in a workshop

1. Use `docs/00-lecture-plan.md` for the 90-minute lecture structure.
2. Use `docs/02-hands-on-lab.md` for the 90-minute lab.
3. Use the Python example first because it has less build friction.
4. Use the C++ example to demonstrate CMake, compiled analysis code, and multi-stage builds.
5. Finish with `docs/03-ci-and-registry.md` to show how the same image becomes a controlled release artifact.
