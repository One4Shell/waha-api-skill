#!/usr/bin/env bash
# waha.sh -- wrapper curl per l'API HTTP di WAHA.
#
# Uso:
#   waha.sh [--out FILE] METHOD PATH [JSON_BODY|@FILE]
#
# Variabili d'ambiente:
#   WAHA_API_KEY   (obbligatoria) chiave inviata come header X-Api-Key
#   WAHA_BASE_URL  (opzionale) default http://100.126.212.169:30010
#
# Esempi:
#   waha.sh GET /api/sessions
#   waha.sh GET '/api/sessions/default/auth/qr?format=raw'
#   waha.sh POST /api/sendText '{"session":"default","chatId":"393331234567@c.us","text":"Ciao"}'
#   waha.sh --out /tmp/qr.png GET /api/sessions/default/auth/qr
set -euo pipefail

BASE_URL="${WAHA_BASE_URL:-http://100.126.212.169:30010}"
API_KEY="${WAHA_API_KEY:-}"

usage() {
  cat <<'EOF'
Uso: waha.sh [--out FILE] METHOD PATH [JSON_BODY|@FILE]

  --out FILE   salva la risposta (anche binaria) in FILE invece che su stdout
  -h, --help   mostra questo aiuto

Variabili: WAHA_API_KEY (obbligatoria), WAHA_BASE_URL (default http://100.126.212.169:30010)
EOF
}

OUT=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out)
      if [[ $# -lt 2 ]]; then echo "Errore: --out richiede un file" >&2; exit 2; fi
      OUT="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) echo "Opzione sconosciuta: $1" >&2; usage >&2; exit 2 ;;
    *) break ;;
  esac
done

if [[ $# -lt 2 ]]; then
  echo "Errore: servono METODO e PERCORSO" >&2
  usage >&2
  exit 2
fi

METHOD="${1^^}"
TARGET="$2"
BODY="${3:-}"

if [[ -z "$API_KEY" ]]; then
  echo "Errore: WAHA_API_KEY non impostata." >&2
  echo "Esportala o passala inline: WAHA_API_KEY=... $0 $METHOD '$TARGET'" >&2
  exit 2
fi

case "$TARGET" in
  http://*|https://*) URL="$TARGET" ;;
  /*) URL="${BASE_URL%/}${TARGET}" ;;
  *) URL="${BASE_URL%/}/${TARGET}" ;;
esac

ARGS=(-sS -X "$METHOD" -H "X-Api-Key: $API_KEY")
if [[ -n "$BODY" ]]; then
  if [[ "$BODY" == @* ]]; then
    BODY_FILE="${BODY#@}"
    if [[ ! -f "$BODY_FILE" ]]; then
      echo "Errore: file body non trovato: $BODY_FILE" >&2
      exit 2
    fi
    BODY="$(cat "$BODY_FILE")"
  fi
  ARGS+=(-H "Content-Type: application/json" --data-binary "$BODY")
fi

if [[ -n "$OUT" ]]; then
  HTTP_CODE="$(curl "${ARGS[@]}" -o "$OUT" -w '%{http_code}' "$URL")"
  if [[ "$HTTP_CODE" =~ ^2 ]]; then
    echo "HTTP $HTTP_CODE -> $OUT"
  else
    echo "HTTP $HTTP_CODE: errore, risposta salvata in $OUT" >&2
    head -c 500 "$OUT" >&2 || true
    echo >&2
    exit 1
  fi
else
  TMP="$(mktemp)"
  trap 'rm -f "$TMP"' EXIT
  HTTP_CODE="$(curl "${ARGS[@]}" -o "$TMP" -w '%{http_code}' "$URL")"
  cat "$TMP"
  if [[ ! "$HTTP_CODE" =~ ^2 ]]; then
    echo "HTTP $HTTP_CODE" >&2
    exit 1
  fi
fi
