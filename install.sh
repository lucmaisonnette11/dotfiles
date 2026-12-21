#!/usr/bin/env bash
# Branche les dotfiles pour l'utilisateur courant. Relancable sans risque :
# il ajoute une ligne a ~/.bashrc et un lien pour nano, il ne remplace rien.
set -eu

DIR=$(cd "$(dirname "$0")" && pwd)
CIBLE="$DIR/bash/luc.bash"

# bash : une seule ligne en bas de ~/.bashrc, ajoutee une seule fois
if grep -qF "$CIBLE" ~/.bashrc 2>/dev/null; then
    echo "bashrc : deja branche"
else
    printf '\n# dotfiles (%s)\n[ -f "%s" ] && . "%s"\n' "$DIR" "$CIBLE" "$CIBLE" >> ~/.bashrc
    echo "bashrc : ligne ajoutee en bas de ~/.bashrc"
fi

# nano : lien symbolique vers le depot ; un ancien ~/.nanorc est garde en .bak
if [ -e ~/.nanorc ] && [ ! -L ~/.nanorc ]; then
    mv ~/.nanorc ~/.nanorc.bak
    echo "nanorc : ancien fichier garde dans ~/.nanorc.bak"
fi
ln -sfn "$DIR/nano/nanorc" ~/.nanorc
echo "nanorc : ~/.nanorc -> $DIR/nano/nanorc"

echo "Fini. Ouvre une nouvelle session pour voir le resultat."
