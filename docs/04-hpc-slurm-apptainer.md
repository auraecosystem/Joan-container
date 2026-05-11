# HPC, Slurm, Apptainer, and the future of normal containers

This section is intentionally pragmatic.

Many HPC sites historically standardized on Apptainer/Singularity-style execution because it fits common site constraints:

- no rootful Docker daemon on compute nodes;
- user identity maps naturally into the job;
- shared filesystems are easy to bind;
- batch jobs can launch containers without giving users elevated host control;
- SIF files are convenient single-file artifacts.

That does not mean Apptainer is the only possible future for scientific containers.

A useful lecture framing is:

```text
Desktop/laptop teaching: Docker Desktop or Podman
Linux/rootless development: Podman
Current HPC execution: often Apptainer/Singularity
Future scheduler-integrated containers: increasingly plausible, site-dependent
```

The key point for new users is not brand loyalty. The key point is the separation between:

1. image format and registry;
2. build tool;
3. runtime tool;
4. scheduler integration;
5. site security policy.

## Slurm example

Build or pull a SIF image, then submit:

```bash
sbatch slurm/run-python-apptainer.sbatch
```

The batch script binds:

```text
$PWD/data    -> /data:ro
$PWD/configs -> /configs:ro
$PWD/output  -> /output
```

That mirrors the Docker/Podman local run command.

## GPU note

For NVIDIA GPUs under Apptainer, the common pattern is:

```bash
apptainer exec --nv image.sif nvidia-smi
```

For Docker/Podman-style runtimes, the common NVIDIA pattern is:

```bash
docker run --rm --gpus all nvidia/cuda:TAG nvidia-smi
```

For AMD GPUs, the relevant ecosystem is ROCm and site-specific device access.
For Intel GPUs/accelerators, the relevant ecosystem is Intel runtime/device exposure such as oneAPI/Level Zero depending on the accelerator and site configuration.

Avoid teaching GPU containers as if the driver lives entirely in the image. The host driver and devices still matter.
