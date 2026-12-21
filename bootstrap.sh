#!/usr/bin/env bash
# installe ou met a jour les dotfiles pour l'utilisateur courant
#   curl -fsSL https://raw.githubusercontent.com/lucmaisonnette11/dotfiles/main/bootstrap.sh | bash
set -eu

DEPOT=https://github.com/lucmaisonnette11/dotfiles.git
DIR="$HOME/dotfiles"

if ! command -v git >/dev/null; then
    if [ "$(id -u)" -eq 0 ] && command -v apt-get >/dev/null; then
        apt-get update -q && apt-get install -y -q git
    else
        echo "git absent : installe-le d'abord (en root : apt install git)" >&2
        exit 1
    fi
fi

if [ -d "$DIR/.git" ]; then
    git -C "$DIR" pull --ff-only
else
    git clone "$DEPOT" "$DIR"
fi

bash "$DIR/install.sh"
