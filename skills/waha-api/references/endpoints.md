# WAHA API — Catalogo endpoint

Percorsi relativi a `WAHA_BASE_URL` (default `http://100.126.212.169:30010`).
Ogni chiamata richiede l'header `X-Api-Key: $WAHA_API_KEY` (gestito da
`scripts/waha.sh`). `{session}` è il nome della sessione (default `default`).
Nel dubbio, i payload di esempio sono in `references/recipes.md`.

## Indice

- [Sessioni](#sessioni)
- [Pairing e autenticazione](#pairing-e-autenticazione)
- [Invio messaggi](#invio-messaggi)
- [Chat e messaggi](#chat-e-messaggi)
- [Contatti](#contatti)
- [Gruppi](#gruppi)
- [Presenza](#presenza)
- [Profilo](#profilo)
- [Status (stories)](#status-stories)
- [Canali (newsletter)](#canali-newsletter)
- [Etichette, LID, media](#etichette-lid-media)
- [Chiamate ed eventi](#chiamate-ed-eventi)
- [API key](#api-key)
- [Osservabilità](#osservabilità)

## Sessioni

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/sessions` | Lista sessioni; query `all=true`, `expand=apps` |
| GET | `/api/sessions/{session}` | Dettagli: `status`, `me`, `config`, `presence`, `timestamps` |
| GET | `/api/sessions/{session}/me` | Info account autenticato (id, pushName, lid) |
| GET | `/api/sessions/{session}/capping` | Quota messaggi verso nuovi contatti |
| GET | `/api/sessions/{session}/timelock` | Restrizione invio nuovi contatti (errore 463) |
| POST | `/api/sessions` | Crea sessione: `{"name":"default","start":true,"config":{...}}` |
| PUT | `/api/sessions/{session}` | Aggiorna: `{"config":{...}}` |
| DELETE | `/api/sessions/{session}` | Elimina sessione (stop + logout) |
| POST | `/api/sessions/{session}/start` | Avvia (idempotente) |
| POST | `/api/sessions/{session}/stop` | Ferma (idempotente) |
| POST | `/api/sessions/{session}/restart` | Riavvia |
| POST | `/api/sessions/{session}/logout` | Logout; body opzionale `{"apps":{"purge":true}}` |

Stati possibili (`status`): `STOPPED`, `STARTING`, `SCAN_QR_CODE`,
`PASSKEY_REQUIRED`, `PASSKEY_CONFIRMATION_REQUIRED`, `WORKING`, `FAILED`.

Endpoint deprecati (usano il body `{"name":"..."}`): `POST /api/sessions/start`,
`/api/sessions/stop`, `/api/sessions/logout`.

## Pairing e autenticazione

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/{session}/auth/qr` | Query `format=image` (default, PNG binario) o `raw` (`{"value":"..."}`) |
| POST | `/api/{session}/auth/request-code` | Body `{"phoneNumber":"39333...","method":"sms"\|"voice"}`; metodo omesso = pairing web |
| GET | `/api/screenshot?session={session}` | Screenshot JPEG della sessione (solo engine WEBJS/WPP) |

Passkey (solo con status `PASSKEY_REQUIRED` /
`PASSKEY_CONFIRMATION_REQUIRED`): `GET /api/{session}/auth/passkey/challenge`,
`POST /api/{session}/auth/passkey`, `GET /api/{session}/auth/passkey/confirmation`,
`POST /api/{session}/auth/passkey/confirm`.

## Invio messaggi

Tutti i body includono `session` e `chatId`; `reply_to` (ID messaggio) e
`mentions` (array di chatId o `["all"]`) sono opzionali dove indicato.

| Metodo | Percorso | Body / note |
|---|---|---|
| POST | `/api/sendText` | `{"session","chatId","text","reply_to"?,"mentions"?,"linkPreview"?,"id"?}` |
| POST | `/api/sendImage` | `{"session","chatId","file","caption"?,"reply_to"?,"mentions"?}` |
| POST | `/api/sendFile` | come sendImage, per documenti |
| POST | `/api/sendVoice` | `{"session","chatId","file","convert":true,"reply_to"?}` |
| POST | `/api/sendVideo` | `{"session","chatId","file","caption"?,"asNote"?,"convert"?,"reply_to"?}` |
| POST | `/api/sendSticker` | `{"session","chatId","file","reply_to"?}` |
| POST | `/api/sendLocation` | `{"session","chatId","latitude","longitude","title","reply_to"?}` |
| POST | `/api/sendContactVcard` | `{"session","chatId","contacts":[{"fullName","phoneNumber","organization"?,"whatsappId"?} \| {"vcard":"..."}]}` |
| POST | `/api/sendPoll` | `{"session","chatId","poll":{"name","options":["A","B"]},"reply_to"?}` |
| POST | `/api/sendPollVote` | `{"session","chatId","pollMessageId","votes":["A"]}` |
| POST | `/api/sendSeen` | `{"session","chatId","messageIds"?,"type"?}` (`type`: `read`\|`played`) |
| POST | `/api/startTyping` | `{"session","chatId"}` |
| POST | `/api/stopTyping` | `{"session","chatId"}` |
| PUT | `/api/reaction` | `{"session","chatId","messageId","reaction":"👍"}` |
| PUT | `/api/star` | `{"session","chatId","messageId","star":true\|false}` |
| POST | `/api/forwardMessage` | `{"session","chatId","messageId"}` (`chatId` = destinazione) |
| POST | `/api/reply` | come sendText (accetta `reply_to`) |
| POST | `/api/send/link-custom-preview` | `{"session","chatId","text","preview":{"url","title","description","image"?}}` |
| GET | `/api/{session}/new-message-id` | `{"id":"..."}` ID pre-generato per invii in batch |
| GET | `/api/sendText?session=&phone=&text=` | Deprecato |

`file` è uno di:

- remoto: `{"url":"https://...","mimetype":"image/jpeg","filename":"foto.jpg"}`
- binario: `{"data":"<base64>","mimetype":"image/jpeg","filename":"foto.jpg"}`

## Chat e messaggi

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/{session}/chats` | Query `limit` (20), `offset`, `sortBy`, `sortOrder=asc\|desc`, `merge` |
| GET | `/api/{session}/chats/overview` | Query `limit`, `offset`, `ids`; riassunto chat con `lastMessage` |
| POST | `/api/{session}/chats/overview` | `{"pagination":{"limit","offset"},"filter":{"ids":[...]}}` |
| DELETE | `/api/{session}/chats/{chatId}` | Elimina chat |
| GET | `/api/{session}/chats/{chatId}/picture` | Query `refresh=false`; `{"url":"..."}` |
| GET | `/api/{session}/chats/{chatId}/messages` | Query sotto; messaggi della chat |
| GET | `/api/{session}/chats/{chatId}/messages/{messageId}` | Singolo messaggio; `downloadMedia`, `merge` |
| POST | `/api/{session}/chats/{chatId}/messages/read` | `{"messages":10,"days":7}` opzionali |
| POST | `/api/{session}/chats/{chatId}/messages/{messageId}/pin` | `{"duration":86400}` (secondi) |
| POST | `/api/{session}/chats/{chatId}/messages/{messageId}/unpin` | — |
| PUT | `/api/{session}/chats/{chatId}/messages/{messageId}` | `{"text","mentions"?,"linkPreview"?}` modifica |
| DELETE | `/api/{session}/chats/{chatId}/messages/{messageId}` | Elimina messaggio |
| DELETE | `/api/{session}/chats/{chatId}/messages` | Svuota chat |
| POST | `/api/{session}/chats/{chatId}/archive` / `unarchive` / `unread` | — |
| GET | `/api/messages?session=&chatId=&limit=` | Deprecato |

Query per `GET .../messages`:

- `limit` (10), `offset`, `sortBy=timestamp`, `sortOrder=asc|desc`
- `downloadMedia=true|false`, `downloadMediaMimetypes=image/jpeg,...`
- `merge=true|false`
- `filter.timestamp.gte`, `filter.timestamp.lte` (inclusivi)
- `filter.fromMe=true|false`
- `filter.ack=ERROR|PENDING|SERVER|DEVICE|READ|PLAYED`

## Contatti

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/contacts/all` | Query `session`, `limit`, `offset`, `sortBy=id\|name`, `sortOrder` |
| GET | `/api/contacts/` | Query `session`, `contactId` |
| GET | `/api/contacts/check-exists` | Query `session`, `phone`; `{"numberExists":true,"chatId":"..."}` |
| GET | `/api/contacts/about` | Query `session`, `contactId` |
| GET | `/api/contacts/profile-picture` | Query `session`, `contactId`, `refresh=false` |
| POST | `/api/contacts/block` | `{"session","contactId"}` |
| POST | `/api/contacts/unblock` | `{"session","contactId"}` |
| GET | `/api/{session}/contacts/{id}` | Dettaglio contatto |
| PUT | `/api/{session}/contacts/{chatId}` | `{"firstName":"...","lastName":"..."}` |

## Gruppi

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/{session}/groups` | Query `limit`, `offset`, `sortBy`, `sortOrder`, `exclude=participants` |
| GET | `/api/{session}/groups/count` | `{"count":N}` |
| GET | `/api/{session}/groups/{id}` | Dettaglio gruppo |
| POST | `/api/{session}/groups` | `{"name":"...","participants":[{"id":"...@c.us"}]}` |
| DELETE | `/api/{session}/groups/{id}` | Elimina gruppo |
| POST | `/api/{session}/groups/{id}/leave` | Esci dal gruppo |
| POST | `/api/{session}/groups/refresh` | Ricarica gruppi dal server |
| GET | `/api/{session}/groups/join-info?code=` | Info prima di entrare (code o link invito) |
| POST | `/api/{session}/groups/join` | `{"code":"https://chat.whatsapp.com/..."}` |
| GET | `/api/{session}/groups/{id}/participants/v2` | Partecipanti (`id`, `pn`, `role`); anche `/participants` |
| POST | `/api/{session}/groups/{id}/participants/add` | `{"participants":[{"id":"...@c.us"}]}` |
| POST | `/api/{session}/groups/{id}/participants/remove` | stesso body |
| POST | `/api/{session}/groups/{id}/admin/promote` | stesso body |
| POST | `/api/{session}/groups/{id}/admin/demote` | stesso body |
| GET/PUT/DELETE | `/api/{session}/groups/{id}/picture` | PUT body `{"file":{...}}` |
| PUT | `/api/{session}/groups/{id}/description` | `{"description":"..."}` |
| PUT | `/api/{session}/groups/{id}/subject` | `{"subject":"..."}` |
| GET | `/api/{session}/groups/{id}/invite-code` | Codice/link invito |
| POST | `/api/{session}/groups/{id}/invite-code/revoke` | Revoca invito |

Impostazioni di sicurezza del gruppo (GET per leggere, PUT per aggiornare):
`/api/{session}/groups/{id}/settings/security/info-admin-only`,
`messages-admin-only`, `member-add-mode`, `member-share-history-mode`,
`membership-approval`. Richieste di ingresso:
`GET /api/{session}/groups/{id}/participants/join-requests`,
`POST .../join-requests/approve`, `POST .../join-requests/reject` (body
`{"requesterId":"..."}` circa). Tag membri:
`GET/PUT /api/{session}/groups/{id}/participants/v2/tags/my`,
`GET .../tags`, `GET .../tags/{participantId}`.

## Presenza

| Metodo | Percorso | Body / note |
|---|---|---|
| POST | `/api/{session}/presence` | `{"presence":"online"\|"offline"}` globale; `{"presence":"typing"\|"recording"\|"paused","chatId":"..."}` per chat |
| GET | `/api/{session}/presence` | Presenze sottoscritte |
| GET | `/api/{session}/presence/{chatId}` | Presenza chat (sottoscrive) |
| POST | `/api/{session}/presence/{chatId}/subscribe` | Sottoscrive eventi presenza |

## Profilo

| Metodo | Percorso | Body / note |
|---|---|---|
| GET | `/api/{session}/profile` | `id`, `name`, `picture` |
| PUT | `/api/{session}/profile/name` | `{"name":"..."}` |
| PUT | `/api/{session}/profile/status` | `{"status":"..."}` (About) |
| PUT | `/api/{session}/profile/picture` | `{"file":{...}}` |
| DELETE | `/api/{session}/profile/picture` | — |

## Status (stories)

| Metodo | Percorso | Body / note |
|---|---|---|
| POST | `/api/{session}/status/text` | `{"text","backgroundColor"?,"font"?,"contacts"?,"canBeReshared"?}` |
| POST | `/api/{session}/status/image` | `{"file","caption"?,"contacts"?}` |
| POST | `/api/{session}/status/voice` | `{"file","convert":true,"backgroundColor"?}` |
| POST | `/api/{session}/status/video` | `{"file","caption"?,"convert"?}` |
| POST | `/api/{session}/status/delete` | `{"id":"...","contacts"?}` |
| GET | `/api/{session}/status/new-message-id` | `{"id":"..."}` |

`contacts` = lista di chatId a cui inviare lo status (omesso = tutti i
contatti).

## Canali (newsletter)

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/{session}/channels` | Lista canali conosciuti |
| POST | `/api/{session}/channels` | Crea canale (body con nome/descrizione) |
| GET | `/api/{session}/channels/{id}` | Dettaglio |
| DELETE | `/api/{session}/channels/{id}` | Elimina |
| GET | `/api/{session}/channels/{id}/messages/preview` | Anteprima messaggi |
| POST | `/api/{session}/channels/{id}/follow` / `unfollow` / `mute` / `unmute` | — |
| POST | `/api/{session}/channels/search/by-view` / `by-text` | Ricerca canali |
| GET | `/api/{session}/channels/search/views` / `countries` / `categories` | Valori per la ricerca |

## Etichette, LID, media

- Etichette (solo account WhatsApp Business):
  `GET /api/{session}/labels`, `POST /api/{session}/labels`,
  `PUT|DELETE /api/{session}/labels/{labelId}`,
  `GET|PUT /api/{session}/labels/chats/{chatId}`,
  `GET /api/{session}/labels/{labelId}/chats`.
- Mapping LID ↔ numero:
  `GET /api/{session}/lids`, `GET /api/{session}/lids/count`,
  `GET /api/{session}/lids/{lid}`, `GET /api/{session}/lids/pn/{phoneNumber}`.
- Media:
  `POST /api/{session}/media/convert/voice` (body `{"file":{...}}` → opus),
  `POST /api/{session}/media/convert/video` (→ mp4).

## Chiamate ed eventi

- `POST /api/{session}/calls/reject` body `{"from":"<chatId>","id":"<callId>"}`
- `POST /api/{session}/events` — invia un messaggio evento/calendario
  (`{"chatId","event":{"name","startTime","endTime"?,"location"?,"description"?}}`)

## API key

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/keys` | Lista API key (id, key, isActive, isAdmin, session, actions) |
| POST | `/api/keys` | Crea chiave: `{"isAdmin":false,"session":"default","isActive":true,"actions":{"read":true,"send":true}}` |
| POST | `/api/keys/media` | Chiave con scope media: `{"session":"default"}` |
| POST | `/api/keys/control` | Chiave con scope controllo sessione: `{"session":"default"}` |
| PUT | `/api/keys/{id}` | Aggiorna |
| DELETE | `/api/keys/{id}` | Elimina |

Azioni disponibili in `actions`: `read`, `send`, `control`, `setting`, `app`,
`delete`.

## Osservabilità

| Metodo | Percorso | Note |
|---|---|---|
| GET | `/api/server/version` | Versione server/WAHA |
| GET | `/api/server/status` | Uptime, startTimestamp, worker |
| GET | `/api/server/environment` | Variabili d'ambiente (query `all=true` per tutte) |
| GET | `/health` | Health check |
| GET | `/api/version` | Deprecato (usa `/api/server/version`) |
| POST | `/api/server/stop` | Ferma/riavvia il server: `{"force":false}` — usare con cautela |
