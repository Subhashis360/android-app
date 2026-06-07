#!/usr/bin/env bash
set -u
echo "App Builder - toolchain setup (Linux/macOS/WSL)"

have() { command -v "$1" >/dev/null 2>&1; }

if have node; then
  echo "node $(node -v) present"
else
  echo "node missing - installing..."
  if have brew; then
    brew install node
  elif have apt-get; then
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash - && sudo apt-get install -y nodejs
  elif have dnf; then
    sudo dnf install -y nodejs
  elif have pacman; then
    sudo pacman -S --noconfirm nodejs npm
  else
    echo "No known package manager. Install Node 18+ from https://nodejs.org or via nvm, then re-run."
  fi
fi

if have node; then echo "node $(node -v)"; fi
if have npm;  then echo "npm  $(npm -v)";  fi

if have node && have npm; then
  echo "OK toolchain ready (expo runs via npx, no global install needed)"
else
  echo "Node/npm not ready - open a new shell so PATH refreshes, then re-run the build."
fi

echo "Optional for native builds (expo run:android): Android SDK + JDK 17 + ANDROID_HOME. Expo Go on a phone needs none of that."
