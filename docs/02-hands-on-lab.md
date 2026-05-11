# Hands-on lab

Duration: approximately 90 minutes.

The lab uses one analysis problem implemented two ways:

1. Python/PyROOT CLI using YAML or JSON config;
2. C++/ROOT/CMake executable using JSON config.

Both operate on the same toy ROOT TTree.

## 1. Build the images

```bash
export CONTAINER_RUNTIME=docker
./scripts/build-python.sh
./scripts/build-cpp.sh
```

With Podman:

```bash
export CONTAINER_RUNTIME=podman
./scripts/build-python.sh
./scripts/build-cpp.sh
```

## 2. Generate toy data

```bash
./scripts/generate-sample-data.sh
```

This creates:

```text
data/example.root
```

## 3. Inspect the configs

```bash
cat configs/example.yaml
cat configs/example.json
```

Teaching prompt:

- Which fields are analysis choices?
- Which fields are data locations?
- Which fields define output artifacts?
- Which fields should be preserved with the result?

## 4. Run the Python/PyROOT analysis

```bash
./scripts/run-python-analysis.sh
```

Equivalent manual command:

```bash
docker run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  root-python-analysis:dev \
  --config /configs/example.yaml
```

Expected output:

```text
output/pyroot_hists.root
```

## 5. Run the C++/CMake analysis

```bash
./scripts/run-cpp-analysis.sh
```

Equivalent manual command:

```bash
docker run --rm \
  -v "$PWD/data:/data:ro" \
  -v "$PWD/configs:/configs:ro" \
  -v "$PWD/output:/output" \
  root-cpp-analysis:dev \
  --config /configs/example.json
```

Expected output:

```text
output/cpp_hists.root
```

## 6. Inspect the outputs

Using the ROOT image interactively:

```bash
docker run --rm -it \
  -v "$PWD/output:/output" \
  --entrypoint root \
  root-python-analysis:dev \
  /output/pyroot_hists.root
```

Inside ROOT:

```cpp
.ls
h_p->Draw()
```

## 7. Discussion points

Ask users to identify the reproducibility boundary.

Contained in the image:

- ROOT;
- Python package or compiled C++ executable;
- Python dependencies;
- default entrypoint.

Not contained in the image:

- input ROOT file;
- analysis config;
- output file;
- runtime command;
- host kernel;
- scheduler configuration;
- GPU driver, if used;
- external services, if used.

## 8. Optional Apptainer conversion

From a registry image:

```bash
apptainer pull root-python-analysis.sif docker://registry.example.org/group/project/root-python-analysis:v1.0.0
```

From a local Docker daemon, where permitted:

```bash
apptainer build root-python-analysis.sif docker-daemon://root-python-analysis:dev
```

Run:

```bash
apptainer exec \
  --bind "$PWD/data:/data:ro" \
  --bind "$PWD/configs:/configs:ro" \
  --bind "$PWD/output:/output" \
  root-python-analysis.sif \
  analyze-root --config /configs/example.yaml
```
