#!/bin/bash
# eFly Planuotė deploy: cd į šitą folderį ir `bash deploy.sh`.
# Įkelia į GitHub Pages: https://efly-audio.github.io/planuote/
set -e
cd "$(dirname "$0")"
REPO="eFly-audio/planuote"
OLD="eFly-audio/dx"

STAMP=$(date +%Y%m%d%H%M%S)
sed -i.bak "s/^const VERSION = .*/const VERSION = 'planuote-$STAMP';/" sw.js && rm -f sw.js.bak

FRESH=0
[ -d .git ] || { git init -q; git branch -M main; FRESH=1; }
printf 'push-setup/\n' > .gitignore
git add -A
git commit -qm "deploy $STAMP" || echo "Nėra pakeitimų commit'ui"

if command -v gh >/dev/null 2>&1; then
  # Vienkartinis pervadinimas dx -> planuote
  if ! gh repo view "$REPO" >/dev/null 2>&1 && gh repo view "$OLD" >/dev/null 2>&1; then
    echo "Pervadinu $OLD -> $REPO..."
    gh repo rename planuote -R "$OLD" --yes
  fi
  if ! gh repo view "$REPO" >/dev/null 2>&1; then
    git remote remove origin 2>/dev/null || true
    gh repo create "$REPO" --public --source . --push
    gh api -X POST "repos/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 || true
    echo ""; echo "Gatava. Po ~1 min: https://efly-audio.github.io/planuote/"; exit 0
  fi
fi
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
# Naujas folderis su sena repo istorija: šitas folderis yra tiesos šaltinis
if [ "$FRESH" = 1 ]; then git push -u origin main --force; else git push -u origin main; fi

echo ""
echo "Gatava. Po ~1 min: https://efly-audio.github.io/planuote/"
