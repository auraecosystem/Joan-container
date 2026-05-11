#!/usr/bin/env python3
from __future__ import annotations

import argparse
from array import array
from math import atan2, pi, sqrt
from pathlib import Path
import random

import ROOT  # type: ignore


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate a small toy ROOT file for the workshop.")
    parser.add_argument("--output", default="data/example.root", help="Output ROOT file path.")
    parser.add_argument("--events", type=int, default=10_000, help="Number of events to generate.")
    parser.add_argument("--seed", type=int, default=12345, help="Random seed.")
    args = parser.parse_args()

    random.seed(args.seed)

    output_path = Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    root_file = ROOT.TFile(str(output_path), "RECREATE")
    tree = ROOT.TTree("Events", "Toy events for the container workshop")

    px = array("f", [0.0])
    py = array("f", [0.0])
    pz = array("f", [0.0])
    p = array("f", [0.0])
    theta = array("f", [0.0])
    sector = array("i", [0])

    tree.Branch("px", px, "px/F")
    tree.Branch("py", py, "py/F")
    tree.Branch("pz", pz, "pz/F")
    tree.Branch("p", p, "p/F")
    tree.Branch("theta", theta, "theta/F")
    tree.Branch("sector", sector, "sector/I")

    for _ in range(args.events):
        px[0] = random.gauss(0.0, 1.0)
        py[0] = random.gauss(0.0, 1.0)
        pz[0] = random.gauss(3.0, 1.25)
        p[0] = sqrt(px[0] ** 2 + py[0] ** 2 + pz[0] ** 2)
        theta[0] = atan2(sqrt(px[0] ** 2 + py[0] ** 2), pz[0])
        if theta[0] < 0:
            theta[0] += pi
        sector[0] = random.randint(1, 6)
        tree.Fill()

    tree.Write()
    root_file.Close()

    print(f"Wrote {args.events} events to {output_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
