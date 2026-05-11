from pathlib import Path

from jlab_root_analysis.config import load_config


def test_load_yaml_config(tmp_path: Path) -> None:
    config_path = tmp_path / "config.yaml"
    config_path.write_text(
        """
        tree: Events
        input:
          file: /data/example.root
        output:
          histogram_file: /output/hists.root
        cuts:
          - name: positive_px
            expression: "px > 0.0"
        histograms:
          - name: h_p
            variable: p
            bins: 10
            min: 0
            max: 1
        """,
        encoding="utf-8",
    )

    cfg = load_config(config_path)
    assert cfg.tree == "Events"
    assert cfg.cuts[0].name == "positive_px"
    assert cfg.histograms[0].bins == 10
