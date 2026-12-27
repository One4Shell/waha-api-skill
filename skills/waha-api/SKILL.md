---
name: waha-api
description: 'Interagisce con l''API HTTP di WAHA (WhatsApp HTTP API) su http://100.126.212.169:30010 per inviare messaggi WhatsApp, leggere chat e messaggi, gestire contatti, gruppi, sessioni, presenza, etichette e webhook. Usa questa skill quando l''utente chiede di mandare un messaggio WhatsApp, leggere o cercare chat e messaggi WhatsApp, controllare lo stato di una sessione o ottenere il QR di pairing, configurare webhook o chiamare endpoint /api/... del server WAHA, anche se non nomina esplicitamente WAHA.'
version: 1.0.0
license: MIT
compatibility: bash, curl
tags: [whatsapp, waha, api, messaging]
---

# WAHA API

Guida operativa per usare l'istanza WAHA (WhatsApp HTTP API) raggiungibile su
`http://100.126.212.169:30010`. Tutti i percorsi in questa skill sono relativi
alla directory di questa skill.

## Configurazione e autenticazione

- **URL base**: `http://100.126.212.169:30010` (già il default dello script;
  override con la variabile `WAHA_BASE_URL`).
- **API key**: ogni chiamata `/api/...` richiede l'header `X-Api-Key: <chiave>`,
  presa dalla variabile d'ambiente `WAHA_API_KEY`.
- **Dashboard**: `http://100.126.212.169:30010/dashboard/` usa HTTP Basic Auth
  (`WAHA_DASHBOARD_USERNAME` / `WAHA_DASHBOARD_PASSWORD`), credenziali diverse
  dalla API key.
- **Mai** scrivere la API key in file, commit o risposte; non stamparla nei
  comandi mostrati all'utente. Se `WAHA_API_KEY` non è impostata, chiedila
  all'utente (o cercala in un secret store) prima di procedere.
- Se una chiamata risponde `401` con
  `{"message":"Unauthorized","statusCode":401}` la API key manca o è errata.
  Se `/dashboard/` risponde `401` con header `WWW-Authenticate: Basic`, servono
  le credenziali della dashboard, non la API key.

Usa sempre lo script `scripts/waha.sh` per le chiamate API: imposta base URL,
header di autenticazione e gestisce gli errori HTTP.

## Workflow

1. **Verifica chiave e connettività**:

   ```bash
   export WAHA_API_KEY="<chiave>"
   scripts/waha.sh GET /api/sessions
   ```

   - `200`: elenco sessioni in JSON.
   - `401`: chiedi all'utente la API key corretta.
   - errore di rete/timeout: verifica che `100.126.212.169:30010` sia
     raggiungibile dalla macchina.

2. **Verifica la sessione** (default `default`; rispetta il nome sessione
   indicato dall'utente):
   - `GET /api/sessions/default` e controlla il campo `status`:
     - `WORKING` → pronta per inviare e leggere.
     - `SCAN_QR_CODE` → serve il pairing: mostra il QR all'utente (vedi
       `references/recipes.md#pairing--qr`) e chiedigli di scansionarlo da
       WhatsApp → Dispositivi collegati.
     - `STARTING` → attendi qualche secondo e ricontrolla.
     - `STOPPED` / `FAILED` → `POST /api/sessions/default/start`; se la sessione
       non esiste, creala con `POST /api/sessions` e body
       `{"name":"default","start":true}`.
     - `PASSKEY_REQUIRED` / `PASSKEY_CONFIRMATION_REQUIRED` → vedi la sezione
       pairing in `references/endpoints.md`.

3. **Esegui l'operazione richiesta** usando gli endpoint in
   `references/endpoints.md` e i payload pronti in `references/recipes.md`.
   Includi sempre `session` nei body e `chatId` per invii/letture di chat.

4. **Verifica e riporta** in modo conciso: ID del messaggio inviato, stato della
   sessione, numero di risultati, ecc. Se la risposta è vuota, dillo; non
   inventare contenuti.

## Regole operative

- Invia messaggi solo ai destinatari richiesti. Per numeri nuovi, invii
  multipli o messaggi di gruppo, conferma prima con l'utente.
- Formato `chatId`:
  - cellulare: `<numero_internazionale_senza_+>@c.us`, es. `393331234567@c.us`;
    in alternativa WAHA accetta anche solo il numero in alcuni endpoint.
  - gruppo: `<id>@g.us`, es. `123456789@g.us`.
  - i messaggi/chat in arrivo possono usare `@lid` (es. `123456789@lid`): usa
    l'ID esattamente come restituito dall'API, non convertirlo a mano.
- Non esporre contenuti privati delle chat oltre a quanto richiesto.
- `POST /api/server/stop` riavvia/ferma il server: usalo solo se l'utente lo
  chiede esplicitamente.
- Se un endpoint risponde `404`, il server potrebbe essere una versione diversa
  di WAHA: controlla `GET /api/server/version` e cerca l'alternativa nel
  catalogo.

## File di supporto

- `scripts/waha.sh` — wrapper `curl` per l'API. Uso:
  `scripts/waha.sh [--out FILE] <METODO> <PERCORSO> [JSON_BODY|@FILE]`.
  Esempi:
  - `scripts/waha.sh GET /api/sessions`
  - `scripts/waha.sh POST /api/sendText '{"session":"default","chatId":"393331234567@c.us","text":"Ciao!"}'`
  - `scripts/waha.sh GET /api/sessions/default/auth/qr?format=raw`
  - `scripts/waha.sh --out /tmp/waha-qr.png GET /api/sessions/default/auth/qr`
- `references/endpoints.md` — catalogo completo degli endpoint raggruppati per
  area (sessioni, invio, chat, contatti, gruppi, presenza, profilo, status,
  canali, etichette, media, API key, observability).
- `references/recipes.md` — esempi JSON pronti, flussi comuni (invio, lettura
  messaggi, pairing/QR, gruppi, webhook) e lista eventi webhook.
