from __future__ import annotations

from pathlib import Path

from .config import AnalysisConfig


def run_analysis(config: AnalysisConfig) -> None:
    # Import ROOT only inside the runtime path so config parsing/tests can run in
    # environments that do not have ROOT installed.
    import ROOT  # type: ignore

    input_path = Path(config.input.file)
    output_path = Path(config.output.histogram_file)

    if not input_path.exists():
        raise FileNotFoundError(f"Input ROOT file does not exist: {input_path}")

    output_path.parent.mkdir(parents=True, exist_ok=True)

    ROOT.EnableImplicitMT()

    node = ROOT.RDataFrame(config.tree, str(input_path))

    print(f"Input file: {input_path}")
    print(f"Tree:       {config.tree}")

    for cut in config.cuts:
        print(f"Applying cut {cut.name}: {cut.expression}")
        node = node.Filter(cut.expression, cut.name)

    histogram_results = []
    for hist in config.histograms:
        print(f"Booking histogram {hist.name}: {hist.variable}")
        model = (hist.name, hist.title, hist.bins, hist.min, hist.max)
        histogram_results.append(node.Histo1D(model, hist.variable))

    print(f"Writing histograms to {output_path}")
    output = ROOT.TFile(str(output_path), "RECREATE")
    try:
        for result in histogram_results:
            result.Write()
    finally:
        output.Close()

    report = node.Report()
    print("Cut-flow report:")
    report.Print()
