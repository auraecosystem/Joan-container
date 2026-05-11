# Python/PyROOT analysis example

This package installs the `analyze-root` command.

It reads a YAML or JSON configuration file, opens a ROOT TTree using `ROOT.RDataFrame`, applies configured cuts, and writes configured histograms to a ROOT output file.

Example inside the container:

```bash
analyze-root --config /configs/example.yaml
```

The input file, config file, and output directory are expected to be supplied by bind mounts.
