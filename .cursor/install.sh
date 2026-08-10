#!/usr/bin/env bash
set -euo pipefail

# Idempotent environment bootstrap for the Motion-Capture-Games repository.
# Runs after the repository is checked out. Safe to run repeatedly.

cd "$(dirname "$0")/.."

# System libraries required at runtime by pygame (SDL2 family) and OpenCV.
# apt is idempotent: already-installed packages are skipped.
sudo apt-get update -qq
sudo apt-get install -y -qq --no-install-recommends \
  python3.12-venv \
  python3-dev \
  libsdl2-2.0-0 \
  libsdl2-image-2.0-0 \
  libsdl2-mixer-2.0-0 \
  libsdl2-ttf-2.0-0 \
  libgl1 \
  libglib2.0-0

# Project Python dependencies live in a local virtual environment (.venv).
python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip wheel
.venv/bin/pip install -r requirements.txt

echo "Environment ready. Run games with: .venv/bin/python <game>.py"
