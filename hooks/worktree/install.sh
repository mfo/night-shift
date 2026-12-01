#!/bin/bash
# Script d'installation du hook post-checkout dans un worktree
#
# Usage:
#   ./install.sh /path/to/worktree
#
# Exemple:
#   ./install.sh ~/dev/demarche.numerique.gouv.fr-poc-haml

set -e

if [ $# -eq 0 ]; then
  echo "Usage: $0 /path/to/worktree"
  echo ""
  echo "Exemple:"
  echo "  $0 ~/dev/demarche.numerique.gouv.fr-poc-haml"
  exit 1
fi

worktree_path="$1"

if [ ! -d "$worktree_path" ]; then
  echo "❌ Erreur: Le répertoire $worktree_path n'existe pas"
  exit 1
fi

if [ ! -d "$worktree_path/.git" ]; then
  echo "❌ Erreur: $worktree_path n'est pas un dépôt git"
  exit 1
fi

echo "==> Installation du hook post-checkout dans $worktree_path"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$worktree_path"

# Pas de core.hooksPath : lefthook refuse de s'installer s'il est défini, et
# git lirait alors des hooks qui ne passent pas par lefthook.
git config --unset-all --local core.hooksPath || true

# .git/hooks est partagé par tous les worktrees : un seul post-checkout suffit.
hooks_dir="$(git rev-parse --path-format=absolute --git-common-dir)/hooks"
mkdir -p "$hooks_dir"
cp "$script_dir/post-checkout" "$hooks_dir/post-checkout"
chmod +x "$hooks_dir/post-checkout"

# Déposer lefthook.yml : c'est ici que night-shift pousse sa config vers le
# repo cible. Le post-checkout ne fait ensuite que la recopier du repo principal
# vers chacun de ses worktrees — il ne remonte jamais dans night-shift.
# Pour mettre à jour la config : éditer le lefthook.yml à la racine de
# night-shift (la source de vérité), puis relancer ce script.
cp "$script_dir/../../lefthook.yml" "$worktree_path/lefthook.yml"

# N'installe que les hooks déclarés dans lefthook.yml : post-checkout reste.
lefthook install

echo "✓ Hook installé avec succès!"
echo ""
echo "Pour tester:"
echo "  cd $worktree_path"
echo "  git checkout -b test-hook"
echo ""
echo "Le hook créera automatiquement une DB unique pour ce worktree."
