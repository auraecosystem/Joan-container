# Instructor notes

## Main narrative

A container is not primarily a convenience tool. For scientific computing it is a reproducibility boundary.

The useful mental model is:

```text
software environment -> image
analysis choices     -> config file
input data           -> mounted read-only
outputs              -> mounted writable directory
execution            -> command line or batch job
provenance           -> all of the above, plus image digest and code commit
```

## Suggested live-demo order

1. Show `Dockerfile`.
2. Build the Python image.
3. Generate toy data.
4. Run Python analysis.
5. Show `containers/cpp/Dockerfile` and explain `AS build` / `AS runtime`.
6. Build the C++ image.
7. Run C++ analysis.
8. Show `.gitlab-ci.yml` and `.github/workflows/container-build.yml`.
9. Explain how a tag produces a release image.

## Likely audience questions

### Why not just use a virtual environment?

A Python virtual environment only manages Python packages. A container can also include ROOT, compilers, system libraries, command-line tools, and a controlled runtime entrypoint.

### Can I put my data in the image?

For small examples, yes. For real analysis, usually no. Large data should be mounted or accessed by explicit, recorded identifiers. The image should contain software, not large mutable datasets.

### Can I install packages interactively inside a running container?

Maybe, but that is usually not reproducible. Put package installation in the Dockerfile or build recipe.

### Why does file ownership look weird?

Containers have their own user namespace and UID/GID mapping behavior. Root inside a container is not always root on the host, especially with rootless runtimes, but bind-mounted files still carry host ownership semantics.

### What should I record in my analysis note?

At minimum:

- image reference and digest;
- Git commit or release tag;
- config file;
- input ROOT file identifiers;
- command line;
- output file names and hashes if practical;
- external services or calibration snapshots.

## Timing advice

The lecture can easily expand. Keep the first live demo minimal. The strongest demonstration is not a complicated analysis; it is the fact that the same command pattern works for Python and C++.
