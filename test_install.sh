#!/bin/bash
# test_install.sh — Tests de validation pour install.sh
# Usage: bash test_install.sh
# Ne exécute PAS install.sh (qui nécessiterait root) — vérifie sa structure.

set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
FAIL=0

check() { # check "description" commande...
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then
    echo "✅ $desc"
  else
    echo "❌ $desc"
    FAIL=1
  fi
}

echo "🧪 Tests install-vps/install.sh"

# 1. Syntaxe bash valide
check "Syntaxe bash valide (bash -n)" bash -n "$DIR/install.sh"

# 2. Shebang présent
check "Shebang #!/bin/bash" grep -q '^#!/bin/bash' "$DIR/install.sh"

# 3. set -euo pipefail (mode strict)
check "Mode strict (set -euo pipefail)" grep -q 'set -euo pipefail' "$DIR/install.sh"

# 4. Vérification root
check "Vérification root (id -u)" grep -q 'id -u' "$DIR/install.sh"

# 5. Sections principales présentes
check "Section système (apt)" grep -q 'apt update' "$DIR/install.sh"
check "Section Docker" grep -q 'docker' "$DIR/install.sh"
check "Section sécurité (ufw/fail2ban)" grep -qE 'ufw|fail2ban' "$DIR/install.sh"

# 6. README existe et non vide
check "README.md présent et non vide" test -s "$DIR/README.md"

# 7. Pas de secret en dur (patterns suspects)
if grep -qE '(password|secret|token|api_key)\s*=\s*["'"'"'][^"'"'"']{8,}' "$DIR/install.sh" 2>/dev/null; then
  echo "❌ Secret potentiel détecté en dur dans install.sh"
  FAIL=1
else
  echo "✅ Aucun secret en dur détecté"
fi

echo ""
if [ "$FAIL" -eq 0 ]; then
  echo "🎉 Tous les tests passent"
  exit 0
else
  echo "💥 Des tests échouent"
  exit 1
fi
