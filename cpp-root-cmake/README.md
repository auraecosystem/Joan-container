# C++/ROOT/CMake analysis example

This executable reads a JSON config, opens a ROOT TTree using `ROOT::RDataFrame`, applies configured string cuts, and writes configured histograms.

The container uses a multi-stage Dockerfile:

- build stage: compiler, CMake, Ninja, nlohmann-json;
- runtime stage: ROOT runtime plus the compiled executable.

Example inside the container:

```bash
root-cpp-analysis --config /configs/example.json
```
