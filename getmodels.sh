#!/bin/bash

# Script per verificare se i modelli in build_all_models.sh 
# sono allineati con quelli presenti nel repo OpenPLi.

# Colori per l'output
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

cd "$(dirname "$0")" || exit 1

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}    CONTROLLO MODELLI OPENPLI vs SCRIPT LOCALE    ${NC}"
echo -e "${BLUE}==================================================${NC}"

# 1. Estrai i modelli dal tuo script (cerca solo le stringhe tra virgolette dopo MODELS_)
grep 'MODELS_' build_all_models.sh | grep -oP '(?<=")[^"]+(?=")' | sort -u > /tmp/models_script.txt

# 2. Estrai i modelli reali presenti nel repo OpenPLi
find meta-* -name "*.conf" -path "*/conf/machine/*" -exec basename {} .conf \; | sort -u > /tmp/models_system.txt

# 3. Trova le differenze
ONLY_IN_SCRIPT=$(comm -23 /tmp/models_script.txt /tmp/models_system.txt)
ONLY_IN_REPO=$(comm -13 /tmp/models_script.txt /tmp/models_system.txt)

# Mostra i risultati
if [ -z "$ONLY_IN_SCRIPT" ]; then
    echo -e "${GREEN}[OK] Nessun modello in più nel tuo script.${NC}"
else
    echo -e "${RED}❌ MODELLI DA RIMUOVERE (nel tuo script ma non supportati da OpenPLi):${NC}"
    echo "$ONLY_IN_SCRIPT" | sed 's/^/   - /'
fi

echo ""

if [ -z "$ONLY_IN_REPO" ]; then
    echo -e "${GREEN}[OK] Il tuo script è perfettamente aggiornato!${NC}"
else
    echo -e "${BLUE}✅ MODELLI DA AGGIUNGERE (supportati da OpenPLi ma assenti nel tuo script):${NC}"
    echo "$ONLY_IN_REPO" | sed 's/^/   + /'
fi
echo ""