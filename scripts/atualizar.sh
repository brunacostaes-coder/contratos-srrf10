#!/bin/bash
# Baixa os contratos da UASG na API pública do Contratos.gov.br e gera dados.json
# Uso: scripts/atualizar.sh            (UASG padrão 170177, ou defina UASG=xxxxx)
set -euo pipefail

UASG="${UASG:-170177}"
API="https://contratos.comprasnet.gov.br/api"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Baixando lista de contratos da UASG $UASG..."
curl -sSf -m 180 --retry 3 "$API/contrato/ug/$UASG" -o "$TMP/lista.json"
QTD=$(jq length "$TMP/lista.json")
echo "$QTD contratos encontrados."
[ "$QTD" -gt 0 ] || { echo "Lista vazia, abortando para não apagar o site."; exit 1; }

echo "Baixando detalhes de cada contrato..."
mkdir -p "$TMP/raw"
jq -r '.[].id' "$TMP/lista.json" | while read -r id; do
  for g in historico responsaveis garantias faturas empenhos itens; do echo "$id $g"; done
done | xargs -P 12 -n 2 sh -c 'curl -s -m 90 --retry 3 "'"$API"'/contrato/$0/$1" -o "'"$TMP"'/raw/$0_$1.json"'

# Qualquer resposta inválida vira lista vazia, mas conta quantas falharam
FALHAS=0
for f in "$TMP"/raw/*.json; do
  if ! jq -e 'type == "array"' "$f" >/dev/null 2>&1; then echo "[]" > "$f"; FALHAS=$((FALHAS+1)); fi
done
echo "Consultas com falha: $FALHAS"
TOTAL=$((QTD * 6))
[ "$FALHAS" -lt $((TOTAL / 10)) ] || { echo "Falhas demais (> 10%), abortando."; exit 1; }

echo "Montando dados.json..."
{
  printf '{"uasg":"%s","atualizado":"%s","contratos":[\n' "$UASG" "$(TZ=America/Sao_Paulo date '+%Y-%m-%dT%H:%M')"
  first=1
  jq -c '.[]' "$TMP/lista.json" | while IFS= read -r line; do
    id=$(jq -r .id <<<"$line")
    [ $first = 1 ] || echo ','
    first=0
    jq -nc --argjson k "$line" \
      --slurpfile h "$TMP/raw/${id}_historico.json" --slurpfile r "$TMP/raw/${id}_responsaveis.json" \
      --slurpfile g "$TMP/raw/${id}_garantias.json" --slurpfile i "$TMP/raw/${id}_itens.json" \
      --slurpfile e "$TMP/raw/${id}_empenhos.json" --slurpfile fa "$TMP/raw/${id}_faturas.json" \
      -f "$RAIZ/scripts/build.jq"
  done
  echo ']}'
} > "$TMP/dados.json"

jq -e '.contratos | length > 0' "$TMP/dados.json" >/dev/null
mv "$TMP/dados.json" "$RAIZ/dados.json"
echo "Pronto: $RAIZ/dados.json"
