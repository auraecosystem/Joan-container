from __future__ import annotations

import argparse
import sys

from .analysis import run_analysis
from .config import load_config


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="analyze-root",
        description="Run a minimal PyROOT RDataFrame analysis from YAML/JSON configuration.",
    )
    parser.add_argument(
        "--config",
        required=True,
        help="Path to YAML or JSON analysis configuration.",
    )
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)

    try:
        config = load_config(args.config)
        run_analysis(config)
    except Exception as exc:  # noqa: BLE001 - CLI should print friendly errors
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
