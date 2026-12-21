#!/usr/bin/env bash
# ajoute une ligne a ~/.bashrc et un lien pour nano ; relancable sans risque
set -eu

DIR=$(cd "$(dirname "$0")" && pwd)
CIBLE="$DIR/bash/luc.bash"

if grep -qF "$CIBLE" ~/.bashrc 2>/dev/null; then
    echo "bashrc : deja branche"
else
    printf '\n# dotfiles (%s)\n[ -f "%s" ] && . "%s"\n' "$DIR" "$CIBLE" "$CIBLE" >> ~/.bashrc
    echo "bashrc : ligne ajoutee en bas de ~/.bashrc"
fi

if [ -e ~/.nanorc ] && [ ! -L ~/.nanorc ]; then
    mv ~/.nanorc ~/.nanorc.bak
    echo "nanorc : ancien fichier garde dans ~/.nanorc.bak"
fi
ln -sfn "$DIR/nano/nanorc" ~/.nanorc
echo "nanorc : ~/.nanorc -> $DIR/nano/nanorc"

echo "Fini. Ouvre une nouvelle session pour voir le resultat."
