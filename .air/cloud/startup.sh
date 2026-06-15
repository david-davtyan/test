#!/usr/bin/env bash
set -euo pipefail

# Install Node.js via nvm if not already installed
export NVM_DIR="${HOME}/.nvm"

if [ ! -d "$NVM_DIR" ]; then
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

# Load nvm
# shellcheck source=/dev/null
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

NODE_VERSION="${NODE_VERSION:-20}"
nvm install "$NODE_VERSION"
nvm use "$NODE_VERSION"
nvm alias default "$NODE_VERSION"

# Persist nvm in shell profiles
for PROFILE in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
  if [ -f "$PROFILE" ] && ! grep -q 'NVM_DIR' "$PROFILE"; then
    cat >> "$PROFILE" <<'EOF'
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
EOF
  fi
done

# Install project dependencies if package.json exists
if [ -f package.json ]; then
  npm ci --prefer-offline 2>/dev/null || npm install
fi

echo "Node $(node --version) and npm $(npm --version) ready."
