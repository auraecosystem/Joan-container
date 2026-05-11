# Codex handoff: MVP repository tasks

This repository is an MVP for a Jefferson Lab container training workshop.

## What is already present

- Python/PyROOT analysis CLI under `python-pyroot/`.
- C++/ROOT/CMake analysis executable under `cpp-root-cmake/`.
- Shared example configs under `configs/`.
- Toy ROOT file generator under `scripts/generate_sample_root.py`.
- Local build/run scripts under `scripts/`.
- GitLab Kaniko CI under `.gitlab/ci/`.
- GitHub Actions workflow for GHCR under `.github/workflows/`.
- Lecture/lab docs under `docs/`.
- Slurm/Apptainer examples under `slurm/`.

## First validation tasks

1. Build the Python image:

   ```bash
   docker build -t root-python-analysis:dev -f Dockerfile .
   ```

2. Generate toy data:

   ```bash
   ./scripts/generate-sample-data.sh
   ```

3. Run Python analysis:

   ```bash
   ./scripts/run-python-analysis.sh
   ```

4. Build the C++ image:

   ```bash
   docker build -t root-cpp-analysis:dev -f containers/cpp/Dockerfile .
   ```

5. Run C++ analysis:

   ```bash
   ./scripts/run-cpp-analysis.sh
   ```


## Important container-base detail

The Python image uses `rootproject/root:6.32.04-ubuntu24.04`. That image has `python3` but does not include `pip` by default. The Dockerfile therefore installs `python3-venv`, creates `/opt/venv` with `--system-site-packages`, and installs the workshop package there. The `--system-site-packages` part is intentional: it keeps PyROOT importable from inside the virtual environment.

Do not replace this with a system-level `python3 -m pip install ...` unless you also handle Ubuntu 24.04's externally-managed Python behavior.

## Likely improvements

- Optionally replace the pinned ROOT tag with a site-approved digest-pinned image.
- Add a real example ROOT file or a deterministic fixture generated in CI.
- Add CI smoke tests that run the containers after build.
- Add `hadolint` or equivalent Dockerfile linting.
- Add a Makefile if desired for teaching-friendly commands.
- Add a small slide deck generated from `docs/00-lecture-plan.md`.
- Add one GPU-specific optional example if the workshop includes GPU users.

## Constraints to preserve

- Keep one repository as the source of truth.
- Keep Python and C++ examples parallel.
- Keep data and configs mounted at runtime.
- Keep the image focused on software, not bundled analysis data.
- Keep GitLab and GitHub CI both functional.
- Keep docs readable by new scientific users, not only container experts.
