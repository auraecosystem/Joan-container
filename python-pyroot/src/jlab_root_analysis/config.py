from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import Any
import json

import yaml


@dataclass(frozen=True)
class InputConfig:
    file: str


@dataclass(frozen=True)
class OutputConfig:
    histogram_file: str


@dataclass(frozen=True)
class CutConfig:
    name: str
    expression: str


@dataclass(frozen=True)
class HistogramConfig:
    name: str
    title: str
    variable: str
    bins: int
    min: float
    max: float


@dataclass(frozen=True)
class AnalysisConfig:
    tree: str
    input: InputConfig
    output: OutputConfig
    cuts: list[CutConfig]
    histograms: list[HistogramConfig]


def _require_mapping(value: Any, context: str) -> dict[str, Any]:
    if not isinstance(value, dict):
        raise ValueError(f"{context} must be a mapping/object")
    return value


def _load_raw_config(path: Path) -> dict[str, Any]:
    if not path.exists():
        raise FileNotFoundError(f"Config file does not exist: {path}")

    text = path.read_text(encoding="utf-8")
    suffix = path.suffix.lower()

    if suffix in {".yaml", ".yml"}:
        loaded = yaml.safe_load(text)
    elif suffix == ".json":
        loaded = json.loads(text)
    else:
        raise ValueError(f"Unsupported config suffix {suffix!r}; use .yaml, .yml, or .json")

    return _require_mapping(loaded, "top-level config")


def load_config(path: str | Path) -> AnalysisConfig:
    raw = _load_raw_config(Path(path))

    input_raw = _require_mapping(raw.get("input"), "input")
    output_raw = _require_mapping(raw.get("output"), "output")

    cuts_raw = raw.get("cuts", [])
    if not isinstance(cuts_raw, list):
        raise ValueError("cuts must be a list")

    hist_raw = raw.get("histograms", [])
    if not isinstance(hist_raw, list) or not hist_raw:
        raise ValueError("histograms must be a non-empty list")

    cuts = [
        CutConfig(
            name=str(_require_mapping(item, f"cuts[{idx}]")["name"]),
            expression=str(_require_mapping(item, f"cuts[{idx}]")["expression"]),
        )
        for idx, item in enumerate(cuts_raw)
    ]

    histograms = []
    for idx, item in enumerate(hist_raw):
        h = _require_mapping(item, f"histograms[{idx}]")
        histograms.append(
            HistogramConfig(
                name=str(h["name"]),
                title=str(h.get("title", h["name"])),
                variable=str(h["variable"]),
                bins=int(h["bins"]),
                min=float(h["min"]),
                max=float(h["max"]),
            )
        )

    return AnalysisConfig(
        tree=str(raw["tree"]),
        input=InputConfig(file=str(input_raw["file"])),
        output=OutputConfig(histogram_file=str(output_raw["histogram_file"])),
        cuts=cuts,
        histograms=histograms,
    )
