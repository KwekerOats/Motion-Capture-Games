#!/usr/bin/env bash
set -euo pipefail

# Idempotent development bootstrap for Motion-Capture-Games.
# Runs after the repository is checked out. Safe to run repeatedly.

cd "$(dirname "$0")/.."

# ---------------------------------------------------------------------------
# 1. System libraries.
#    pygame needs the SDL2 family; OpenCV needs libGL/glib; Xvfb provides a
#    virtual display so the (otherwise GUI) games can run headlessly.
#    apt is idempotent: already-installed packages are skipped.
# ---------------------------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y -qq --no-install-recommends \
  python3.12-venv \
  python3-dev \
  libsdl2-2.0-0 \
  libsdl2-image-2.0-0 \
  libsdl2-mixer-2.0-0 \
  libsdl2-ttf-2.0-0 \
  libfreetype6 \
  libportmidi0 \
  libjpeg-turbo8 \
  libgl1 \
  libglib2.0-0 \
  xvfb \
  x11-utils \
  fonts-dejavu-core

# ---------------------------------------------------------------------------
# 2. Python virtual environment (.venv) with pinned project dependencies.
# ---------------------------------------------------------------------------
python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip wheel
.venv/bin/pip install -r requirements.txt

# ---------------------------------------------------------------------------
# 3. Case-insensitive asset aliases.
#    The games were authored on Windows and load assets with UPPERCASE
#    extensions (e.g. 'background.PNG'), while the committed files use
#    lowercase extensions ('background.png'). Linux is case-sensitive, so we
#    create uppercase-extension symlinks pointing at the real lowercase files.
#    This adapts the environment WITHOUT modifying any application code, and is
#    idempotent (existing correct links are left untouched).
# ---------------------------------------------------------------------------
for f in *.png *.jpg *.jpeg *.gif *.wav *.mp3 *.ttf *.otf; do
  [ -e "$f" ] || continue          # skip when a glob matches nothing
  [ -L "$f" ] && continue          # never alias an alias
  base="${f%.*}"
  ext="${f##*.}"
  alias_name="${base}.${ext^^}"    # uppercase the extension
  if [ "$alias_name" != "$f" ] && [ ! -e "$alias_name" ]; then
    ln -s "$f" "$alias_name"
  fi
done

echo
echo "Environment ready."
echo "Run a game on a virtual display, e.g.:"
echo "  Xvfb :99 -screen 0 1280x720x24 &"
echo "  DISPLAY=:99 SDL_AUDIODRIVER=dummy .venv/bin/python 'pong good.py'"
