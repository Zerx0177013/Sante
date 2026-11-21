#!/bin/bash

# ============================================================
#  Script de déploiement : Sante (Spring + roro) → Tomcat
#  Usage : bash deploy.sh [chemin/vers/app]
#          (par défaut : le dossier app/ à côté de ce script)
# ============================================================

set -e  # Arrêt immédiat si une commande échoue

# ── Configuration ──────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${1:-$SCRIPT_DIR/app}"     # dossier contenant le pom.xml
TOMCAT_HOME="/home/rohan/Documents/tomcat/tomcat"
TOMCAT_WEBAPPS="$TOMCAT_HOME/webapps"

# Nom de l'application dans Tomcat (http://localhost:8080/sante/)
APP_NAME="sante"

# WAR généré par Maven (<finalName>sante</finalName> dans le pom.xml)
WAR_FILE="$PROJECT_DIR/target/sante.war"

# Le fichier copié dans Tomcat
DEST="$TOMCAT_WEBAPPS/${APP_NAME}.war"

# ── Couleurs ───────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()   { echo -e "${GREEN}✔ $1${NC}"; }
warn() { echo -e "${YELLOW}⚠ $1${NC}"; }
err()  { echo -e "${RED}✘ $1${NC}"; exit 1; }

echo ""
echo "========================================"
echo "  Déploiement Application → Tomcat"
echo "========================================"
echo ""

# ── 1. Vérifications préliminaires ────────────────────────
[ -f "$PROJECT_DIR/pom.xml" ] || err "pom.xml introuvable dans : $PROJECT_DIR"
[ -d "$TOMCAT_WEBAPPS" ]      || err "Dossier Tomcat introuvable : $TOMCAT_WEBAPPS"

# On vérifie d'abord 'mvn', sinon on teste le wrapper Maven './mvnw' s'il est présent
if command -v mvn &>/dev/null; then
    MVN_CMD="mvn"
elif [ -x "$PROJECT_DIR/mvnw" ]; then
    MVN_CMD="./mvnw"
else
    err "Maven (mvn) ou ./mvnw introuvable."
fi

ok "Projet trouvé      : $PROJECT_DIR"
ok "Tomcat webapps     : $TOMCAT_WEBAPPS"

# ── 2. Build Maven ─────────────────────────────────────────
echo ""
echo "[ 1/3 ] Build de l'Application (avec inclusion du Framework)..."
cd "$PROJECT_DIR"

# Maven va automatiquement chercher le JAR du framework dans ton ~/.m2 et créer le .war
$MVN_CMD clean package -DskipTests -q && ok "Build réussi → $WAR_FILE" || err "Échec du build Maven"
[ -f "$WAR_FILE" ] || err "WAR introuvable après le build : $WAR_FILE"

# ── 3. Suppression de l'ancienne version ───────────────────
echo ""
echo "[ 2/3 ] Nettoyage de l'ancienne version dans Tomcat..."

if [ -f "$DEST" ]; then
    rm -f "$DEST"
    warn "Ancien WAR supprimé : $DEST"
fi

if [ -d "$TOMCAT_WEBAPPS/${APP_NAME}" ]; then
    rm -rf "$TOMCAT_WEBAPPS/${APP_NAME}"
    warn "Ancien dossier déployé supprimé : $TOMCAT_WEBAPPS/${APP_NAME}"
fi

# ── 4. Copie du nouveau WAR ────────────────────────────────
echo ""
echo "[ 3/3 ] Déploiement du nouveau WAR..."
cp "$WAR_FILE" "$DEST" && ok "WAR copié → $DEST"

# ── Résumé ─────────────────────────────────────────────────
echo ""
echo "========================================"
ok "Déploiement terminé !"
echo ""
echo "  → Démarrer Tomcat si ce n'est pas fait :"
echo "    $TOMCAT_HOME/bin/startup.sh"
echo ""
echo "  → Accéder à l'application (FrontController sur /app/*) :"
echo "    http://localhost:8080/${APP_NAME}/app/"
echo ""
echo "  → Voir les logs en temps réel :"
echo "    tail -f $TOMCAT_HOME/logs/catalina.out"
echo "========================================"