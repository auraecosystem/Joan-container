# Lecture plan: Containers for Reproducible Scientific Computing at Jefferson Lab

Duration: approximately 90 minutes.

Audience: new scientific users who need to run analysis software locally, on shared systems, and eventually in batch/HPC contexts.

## Primary learning objectives

By the end of the lecture, users should be able to explain:

1. what a container image is;
2. how layers, tags, and digests relate;
3. what happens during a build;
4. what happens at runtime;
5. why volume mounts and network access are powerful but weaken isolation;
6. why Docker Desktop, Podman, and Apptainer all exist in the scientific computing ecosystem;
7. how GPUs are exposed into containers;
8. why CI-built containers are better than manual image builds for scientific workflows.

## 90-minute outline

| Time | Section | Goal |
|---:|---|---|
| 0:00-0:10 | Motivation | Reproducibility pain: local laptop, farm, ROOT, compilers, Python, LD_LIBRARY_PATH |
| 0:10-0:30 | Image theory | Images, layers, checksums/digests, tags, registry, build cache |
| 0:30-0:40 | Build vs run | Dockerfile instructions versus runtime flags/config/data |
| 0:40-0:55 | Ephemeral containers | Containers are disposable until mounts/network/secrets/external state enter |
| 0:55-1:05 | Containers vs VMs | Shared kernel, smaller images, fast startup, weaker full-machine isolation |
| 1:05-1:25 | Tools | Docker Desktop, Podman/rootless/userns, Apptainer on HPC, Slurm policy reality |
| 1:25-1:35 | GPUs | NVIDIA runtime/toolkit, Apptainer `--nv`, AMD ROCm, Intel runtime/device exposure |
| 1:25-1:30 | Transition | Show the ROOT analysis problem and move to hands-on |

The table intentionally slightly overfills the 90-minute block. In practice, compress GPUs and tool comparison if the audience is primarily CPU analysis users.

## One-slide thesis

```text
Build software into the image.
Mount data and configuration at runtime.
Record image digest, input identifiers, config, command, and outputs.
Automate image builds through CI.
```

## Suggested framing

Avoid presenting containers as magic preservation. Containers preserve a user-space environment. They do not fully preserve:

- host kernel behavior;
- batch scheduler behavior;
- GPU driver behavior;
- remote database state;
- mutable network resources;
- site authorization policy;
- the meaning of an unversioned calibration source.

A good scientific result records all external dependencies that can affect the result.
