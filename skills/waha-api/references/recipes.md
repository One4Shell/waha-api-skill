# WAHA API — Ricette ed esempi

Esempi pratici con `scripts/waha.sh` (assume `WAHA_API_KEY` esportata) e
`session` = `default`. Tutti i payload sono JSON.

## Indice

- [Pairing / QR](#pairing--qr)
- [Inviare un messaggio di testo](#inviare-un-messaggio-di-testo)
- [Inviare media](#inviare-media)
- [Altri invii](#altri-invii)
- [Leggere chat e messaggi](#leggere-chat-e-messaggi)
- [Contatti](#contatti)
- [Gruppi](#gruppi)
- [Presenza e "sta scrivendo"](#presenza-e-sta-scrivendo)
- [Webhook](#webhook)
- [Gestione errori](#gestione-errori)

## Pairing / QR

Una sessione nuova parte in `SCAN_QR_CODE`. Per mostrare il QR:

```bash
# QR come stringa (da trasformare in immagine o mostrare all'utente)
scripts/waha.sh GET '/api/sessions/default/auth/qr?format=raw'
# -> {"value":"2@..."}

# QR come immagine PNG
scripts/waha.sh --out /tmp/waha-qr.png GET /api/sessions/default/auth/qr
```

Passi: crea la sessione se manca, avvia, mostra il QR, attendi che l'utente
lo scansion da WhatsApp → Dispositivi collegati, poi verifica:

```bash
scripts/waha.sh POST /api/sessions '{"name":"default","start":true}'
scripts/waha.sh GET /api/sessions/default
```

Quando `status` diventa `WORKING` la sessione è collegata (campo `me` con i
dati dell'account). Il QR scade dopo poco: se la sessione resta
`SCAN_QR_CODE`, rigeneralo.

Pairing con codice (senza QR):

```bash
scripts/waha.sh POST /api/sessions/default/auth/request-code \
  '{"phoneNumber":"393331234567","method":"sms"}'
# method: "sms" | "voice"; omesso = pairing web
```

## Inviare un messaggio di testo

```bash
scripts/waha.sh POST /api/sendText '{
  "session": "default",
  "chatId": "393331234567@c.us",
  "text": "Ciao! Messaggio di test."
}'
```

Opzioni utili nel body: `reply_to` (ID del messaggio a cui rispondere),
`mentions` (array di chatId, oppure `["all"]` nei gruppi), `linkPreview`
(bool), `linkPreviewHighQuality` (bool), `id` (ID pre-generato).

Risposta: oggetto messaggio WAHA (contiene `id`, `timestamp`, `from`, `to`,
`body`, `_data`).

## Inviare media

`file` accetta due forme:

```json
{"url": "https://example.com/foto.jpg", "mimetype": "image/jpeg", "filename": "foto.jpg"}
```

```json
{"data": "<base64 senza prefisso data:>", "mimetype": "application/pdf", "filename": "doc.pdf"}
```

Endpoint (body con `session`, `chatId`, `file`):

- immagine: `POST /api/sendImage` + `caption`
- documento: `POST /api/sendFile` + `caption`
- voce: `POST /api/sendVoice` + `convert: true` (converte in opus con ffmpeg)
- video: `POST /api/sendVideo` + `caption`, `asNote` (video rotondo), `convert`
- sticker: `POST /api/sendSticker`

Esempio:

```bash
scripts/waha.sh POST /api/sendImage '{
  "session": "default",
  "chatId": "393331234567@c.us",
  "file": {"url": "https://picsum.photos/1024", "mimetype": "image/jpeg", "filename": "foto.jpg"},
  "caption": "Guarda questa foto"
}'
```

Per file locali grandi conviene passare il body da file:
`scripts/waha.sh POST /api/sendFile @/tmp/body.json` (il file deve contenere
il JSON completo, base64 incluso; limite body server 50 MB).

## Altri invii

```bash
# Posizione
scripts/waha.sh POST /api/sendLocation '{
  "session":"default","chatId":"393331234567@c.us",
  "latitude":45.4642,"longitude":9.1900,"title":"Duomo di Milano"
}'

# Sondaggio
scripts/waha.sh POST /api/sendPoll '{
  "session":"default","chatId":"393331234567@c.us",
  "poll":{"name":"Pizza stasera?","options":["Sì","No","Forse"]}
}'

# Voto a un sondaggio
scripts/waha.sh POST /api/sendPollVote '{
  "session":"default","chatId":"393331234567@c.us",
  "pollMessageId":"false_393331234567@c.us_AAAAAAAAAAAAAAAAAAAA",
  "votes":["Sì"]
}'

# Contatto vCard (contatti strutturati oppure vcard string)
scripts/waha.sh POST /api/sendContactVcard '{
  "session":"default","chatId":"393331234567@c.us",
  "contacts":[{"fullName":"Mario Rossi","phoneNumber":"+39 333 123 4567"}]
}'

# Segna come letto (senza messageIds: tutta la chat)
scripts/waha.sh POST /api/sendSeen '{"session":"default","chatId":"393331234567@c.us"}'

# Reazione a un messaggio
scripts/waha.sh PUT /api/reaction '{
  "session":"default","chatId":"393331234567@c.us",
  "messageId":"false_393331234567@c.us_AAAAAAAAAAAAAAAAAAAA","reaction":"👍"
}'

# Stella / inoltro
scripts/waha.sh PUT /api/star '{"session":"default","chatId":"393331234567@c.us","messageId":"...","star":true}'
scripts/waha.sh POST /api/forwardMessage '{"session":"default","chatId":"393339999999@c.us","messageId":"..."}'
```

## Leggere chat e messaggi

```bash
# Elenco chat
scripts/waha.sh GET '/api/sessions/default/chats?limit=20&offset=0&sortOrder=desc'

# Panoramica chat (id, name, picture, lastMessage) - comoda per risolvere un nome in chatId
scripts/waha.sh GET '/api/sessions/default/chats/overview?limit=20'

# Ultimi messaggi di una chat
scripts/waha.sh GET '/api/sessions/default/chats/393331234567%40c.us/messages?limit=10&downloadMedia=false&sortOrder=desc'

# Filtri messaggi (query params)
# limit, offset, sortBy=timestamp, sortOrder=asc|desc, downloadMedia=true|false
# filter.timestamp.gte / filter.timestamp.lte (timestamp inclusivi)
# filter.fromMe=true|false, filter.ack=ERROR|PENDING|SERVER|DEVICE|READ|PLAYED

# Singolo messaggio
scripts/waha.sh GET '/api/sessions/default/chats/393331234567%40c.us/messages/<messageId>?downloadMedia=false'

# Segna come letti gli ultimi N messaggi
scripts/waha.sh POST /api/sessions/default/chats/393331234567%40c.us/messages/read '{"messages":10}'

# Modifica / elimina / pin
scripts/waha.sh PUT /api/sessions/default/chats/393331234567%40c.us/messages/<messageId> '{"text":"Testo corretto"}'
scripts/waha.sh DELETE /api/sessions/default/chats/393331234567%40c.us/messages/<messageId>
scripts/waha.sh POST /api/sessions/default/chats/393331234567%40c.us/messages/<messageId>/pin '{"duration":86400}'
```

Nota: nei percorsi `chatId` può contenere `@`/`%40`; l'endpoint legacy
`GET /api/messages?session=default&chatId=...&limit=10` esiste ancora ma è
deprecato.

## Contatti

```bash
# Verifica se un numero è su WhatsApp
scripts/waha.sh GET '/api/contacts/check-exists?session=default&phone=393331234567'
# -> {"numberExists":true,"chatId":"393331234567@c.us"}

# Cerca contatti
scripts/waha.sh GET '/api/contacts/all?session=default&limit=20&sortBy=name'
scripts/waha.sh GET '/api/contacts/?session=default&contactId=393331234567%40c.us'
```

## Gruppi

```bash
scripts/waha.sh GET '/api/sessions/default/groups?limit=20&sortOrder=desc'
scripts/waha.sh GET /api/sessions/default/groups/<group-id>
scripts/waha.sh POST /api/sessions/default/groups '{"name":"Team","participants":[{"id":"393331234567@c.us"}]}'
scripts/waha.sh POST /api/sessions/default/groups/<group-id>/participants/add '{"participants":[{"id":"393331234567@c.us"}]}'
scripts/waha.sh POST /api/sessions/default/groups/<group-id>/participants/remove '{"participants":[{"id":"393331234567@c.us"}]}'
scripts/waha.sh POST /api/sessions/default/groups/join '{"code":"https://chat.whatsapp.com/XXXXXXXX"}'
scripts/waha.sh POST /api/sessions/default/groups/<group-id>/leave
```

## Presenza e "sta scrivendo"

```bash
scripts/waha.sh POST /api/startTyping '{"session":"default","chatId":"393331234567@c.us"}'
scripts/waha.sh POST /api/stopTyping  '{"session":"default","chatId":"393331234567@c.us"}'
scripts/waha.sh POST /api/sessions/default/presence '{"presence":"online"}'
scripts/waha.sh POST /api/sessions/default/presence '{"presence":"typing","chatId":"393331234567@c.us"}'
```

## Webhook

I webhook si configurano per sessione nella `config` della sessione
(`config.webhooks`). Per non sovrascrivere altre impostazioni:

1. leggi la sessione: `scripts/waha.sh GET /api/sessions/default`
2. prendi `config`, aggiungi/aggiorna `webhooks`
3. aggiorna: `PUT /api/sessions/default` con body `{"config": <config completo>}`

Esempio di `webhooks`:

```json
[
  {
    "url": "https://example.com/waha-webhook",
    "events": ["message", "session.status"],
    "customHeaders": [{"name": "X-My-Header", "value": "valore"}],
    "retries": {"policy": "linear", "delaySeconds": 2, "attempts": 15},
    "hmac": {"key": "segreto-condiviso"}
  }
]
```

Eventi principali (enum `WAHAEvents`):

- `session.status`, `state.change`, `engine.event`
- `message`, `message.any`, `message.reaction`, `message.ack`,
  `message.ack.group`, `message.waiting`, `message.revoked`, `message.edited`
- `group.join`, `group.leave`, `group.v2.join`, `group.v2.leave`,
  `group.v2.update`, `group.v2.participants`,
  `group.v2.participants.join-request`, `group.v2.participants.tag`
- `presence.update`, `poll.vote`, `poll.vote.failed`, `chat.archive`
- `call.received`, `call.accepted`, `call.rejected`
- `label.upsert`, `label.deleted`, `label.chat.added`, `label.chat.deleted`
- `event.response`, `event.response.failed`
- `"*"` per tutti gli eventi

In alternativa i webhook globali si configurano lato server con le variabili
d'ambiente `WHATSAPP_HOOK_URL`, `WHATSAPP_HOOK_EVENTS`,
`WHATSAPP_HOOK_CUSTOM_HEADERS` (`chiave:valore;chiave2:valore2`),
`WHATSAPP_HOOK_HMAC_KEY`, `WHATSAPP_HOOK_RETRIES_POLICY`,
`WHATSAPP_HOOK_RETRIES_DELAY_SECONDS`, `WHATSAPP_HOOK_RETRIES_ATTEMPTS`
(richiedono accesso al server/riavvio, non sono modificabili via API).

## Gestione errori

| Risposta | Causa tipica | Azione |
|---|---|---|
| `401 {"message":"Unauthorized","statusCode":401}` | API key mancante/errata | chiedi la chiave corretta, verifica `X-Api-Key` |
| `401` con `WWW-Authenticate: Basic` | endpoint dashboard/swagger | servono le credenziali dashboard |
| `422` / `400` con `message` | body o query non validi | leggi il messaggio, correggi i campi |
| `404` su endpoint noto | versione WAHA diversa | `GET /api/server/version`, cerca alternativa nel catalogo |
| `500` con sessione non `WORKING` | sessione non avviata/scollegata | `GET /api/sessions/{session}`, avvia o rifai il pairing |
| timeout / connection refused | host/porta non raggiungibili | verifica rete e `http://100.126.212.169:30010` |
