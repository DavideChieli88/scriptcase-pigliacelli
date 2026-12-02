# Mail Flavia — risposta a Erik (acquisita il 02/12/2026)

Risposta di **Flavia Pigliacelli** alla mail di Erik Capoccetta del **lunedì 23/11/2026** (oggetto: aggiornamento SAL, nuove funzionalità, tempistiche). Nel testo incollato non c’è la data di invio della risposta: è stata acquisita il **02/12/2026**.

Prevale, sui punti che tocca, su call 17/11 e mail 06/11. Le domande («confermate», «corretto?») restano aperte: non sono decisioni.

Destinatari della mail di Erik (citata): Flavia Pigliacelli, Davide Marcoccia; cc Davide Chieli, Filippo Di Prima.

---

## Testo

Buonasera Erik,

nell’email in calce trovi alcune nostre considerazioni.

Inoltre, ti chiediamo conferma che la sincronizzazione delle tratte, per la formazione delle appendici successive alla stipulazione del contratto, avvenga anche in caso di variazione di tariffe, sia in aumento che in diminuzione.

A presto

Un saluto

Flavia

Da: Erik Capoccetta — Inviato: lunedì 23 novembre 2026 10:02  
A: Flavia Pigliacelli; Davide Marcoccia  
Cc: Davide Chieli; Filippo Di Prima  
Oggetto: Aggiornamento stato avanzamento lavori, nuove funzionalità e tempistiche di sviluppo

I commenti di Flavia sono nel corpo della mail di Erik, accanto al punto a cui rispondono.

### Attività completate (Erik) e note di Flavia

- **Sync tratte SGA** (tempi + blocco di concorrenza). In testa alla mail Flavia chiede conferma che le appendici successive al contratto nascano anche da una variazione di tariffa, in aumento e in diminuzione.
- **Denominazione appendici.** Erik: formato «Appendice numero X del contratto numero Y». Flavia: l’errore persiste. Un’appendice successiva alla sottoscrizione, in alcune sezioni del portale, si chiama ancora «Allegato A»; in altre «Contratto#5» del Contratto#4. Il file deve chiamarsi **Appendice X al Contratto Y**. Le appendici dello stesso contratto hanno numerazione progressiva. Anche la mail al vettore le chiama Allegato A o Contratto.
- **Doppio invio.** Erik: si mantiene, per il controllo operativo. Flavia: «Vale solo per il Contratto? Corretto?»
- **Griglie, filtri, ricerche** (anche maiuscole/minuscole): Erik invita a ritestare. Nessuna nota di Flavia.
- **Permessi firma Flavia** (OTP sempre a Marcello). Flavia precisa:
  - **Contratto:** la mail va alla PEC `pigliacelli.marcello@pec.pigliacelli.it`; l’OTP a Marcello.
  - **Appendici:** la mail va alla PEC `vettori@pec.pigliacelli.it` (creata apposta); l’OTP a un numero dedicato che comunicheranno a stretto giro. A firmare è sempre Marcello.

### Nuove funzionalità (Erik chiedeva approvazione)

- **Documenti subvettori:** area divisa tra documenti caricati dal subvettore e documenti inviati da Pigliacelli (presa visione oppure firma con riquadri). Flavia conferma le esigenze: inviare ai vettori la documentazione ricevuta dai committenti; avere prova di ricezione (firma digitale e presa visione) con valore probatorio; poter visionare e modificare contratto e appendici. Sugli aspetti tecnici (editor, ecc.) si rimettono a Digiweb, fermo il valore probatorio della firma.
- **Editor HTML del contratto** (archivio + modifica prima dell’invio, tag dinamici, riquadri prima di ogni invio). Erik: solo il contratto, non gli altri documenti. Flavia: **rendere modificabili anche le appendici**. Il contratto di trasporto cambia anche per legge o decreto, non solo per la parte commerciale: devono restare conformi.

### Test segnalati da Flavia

- Se un operatore Pigliacelli rifiuta un documento caricato dal vettore (esempio: data errata), al vettore non arriva alcuna comunicazione. Avevano già chiesto mail e notifica nel portale.
- Alla firma del contratto e delle appendici Marcello riceve **due** mail per lo stesso documento e lo stesso vettore. In una il vettore è la ragione sociale, nell’altra è solo «subvettore». Foto allegate (sotto).

### Tempi

Erik: rilascio per i test del cliente il **21 dicembre 2026**, e richiesta di approvazione esplicita per lo sviluppo definitivo. Flavia non sposta la data.

---

## Allegati (due mail a Marcello, stessa appendice)

Stesso oggetto, stesso link EasyGN (`youassign.app/signatures/42158416-c481-4588-b456-7195cc334b68?s=6d2814dbc0b506f0f567134ac5fc7c613f4ac49f141210ba0b25272adacad3cdc6…`), stesso bottone «Apri il link di firma».

| | Testo |
|--|--|
| Mail 1 | «Marcello Pigliacelli, di seguito il link per firmare l’appendice #1 al contratto #4, già firmato dal **subvettore**.» |
| Mail 2 | «Marcello Pigliacelli, di seguito il link per firmare l’appendice #1 al contratto #4, già firmato da **PROVA 25NOVEMBRE 2026**.» |

L’oggetto di queste due mail al committente è già «Firma Appendice #1 al contratto #4». Il difetto di nome «Allegato A» / «Contratto#» che Flavia segnala è sul portale e sulla mail al **vettore**, non su queste due.

---

## Punti

### 1. Appendici anche se la tariffa scende — conferma aperta

- Flavia chiede conferma: dopo il contratto, la sync delle tratte deve creare l’appendice anche se la tariffa **aumenta o diminuisce**.
- In codice il tipo **3** è già la variazione tariffa (`variazione_contratto`). I job SGA in produzione scartano le righe con `IMPORTO_UNITARIO` nullo o non positivo (`check_new_trips_fast` e `*_basevettori`). Quel filtro è «importo assente o zero», non «solo aumenti». La conferma va data a Flavia; non è una decisione già chiusa in call.

### 2. Nome appendice — il cliente dice che l’errore c’è ancora

- Ovunque (portale, file, mail al vettore): **Appendice X al Contratto Y**.
- X progressivo sulle appendici di quello stesso contratto. Non «Allegato A». Non «Contratto#5» al posto dell’appendice del contratto #4.
- La call 17/11 (D2) e il backlog B7 lo davano per fatto. Questa mail lo riapre. Le due mail a Marcello allegate usano già «Appendice #1 al contratto #4».

### 3. Doppio invio — domanda, non cambio di decisione

- Flavia chiede se il doppio invio vale **solo per il contratto**. Non dice di toglierlo dalle appendici.
- Resta la decisione del 17/11 (doppio invio mantenuto) finché Erik non risponde.

### 4. PEC e OTP: contratto e appendici diversi

- **Contratto:** mail a `pigliacelli.marcello@pec.pigliacelli.it`. OTP a Marcello.
- **Appendici:** mail a `vettori@pec.pigliacelli.it`. OTP a un numero che devono ancora comunicare. Firma comunque di Marcello.
- Il 17/11 (D4) dava a Flavia i permessi di firma e lasciava l’OTP a Marcello, senza queste due PEC.

### 5. Anche le appendici si devono poter modificare

- Erik limitava l’editor HTML al contratto. Flavia chiede di poter visionare e modificare **anche le appendici**, per gli aggiornamenti di legge, non solo per il commerciale.
- Supera, su questo punto, la call 17/11 (D10: editor solo contratto; tipo 2/3 restano il report tabella). Privacy, 231 e manuale non sono in questa richiesta.

### 6. Rifiuto di un documento del vettore — Flavia non lo vede, in locale c’è

- Flavia: se un operatore rifiuta un documento del vettore (esempio data errata), al vettore non arriva niente. Lo avevano già chiesto come mail e notifica nel portale.
- Nel codice c’è già. App **`form_documenti`**, evento **`onAfterUpdate`** (stesso blocco in `form_documenti_v2_onAfterUpdate`): il pulsante **Invia per correzione** mette il cookie `doc_invia_correzione`, poi parte solo se chi salva non è il subvettore (`group_id` diverso da 2) e lo stato non è già 3.
- Effetto: stato **3 Da revisionare**, `is_not_ok = 1`, notifica Scriptcase al login del documento (`{login}`) e mail «Documento da correggere» a `subvettori.login_subvettore`. Oggetto: `Documento da correggere — {tipo} (#{id})`. Log: `MAIL_DOCS` / `notifica revisione` e `mail revisione inviata`.
- In locale questo passaggio funziona. In UAT non partiva niente: `onAfterUpdate` leggeva solo la prima riga di `sec_users_groups`. Se l’operatore ha anche il gruppo 2, quella riga è spesso 2 e il ramo (stato 3, mail, notifica) non entra. In più il pulsante si appoggiava a un cookie, che in UAT spesso non arriva, e `onValidate` bloccava il salvataggio. Ora lo staff (gruppi 1, 3 o 5) resta staff anche con il gruppo 2, e il flag viaggia nel POST (`is_not_ok` e `doc_invia_correzione`). Da ripubblicare su `form_documenti`: `onAfterUpdate`, `onValidate` e il JavaScript di `btn_invia_correzione`. Nel log `MAIL_DOCS`, se si ferma ancora, c’è la riga `correzione NON inviata`.

### 7. Due mail di firma a Marcello per lo stesso documento

- Contratto e appendici: due mail, stesso vettore, stesso link. Una dice «subvettore», l’altra la ragione sociale.
- Caso allegato: appendice #1 del contratto #4, vettore PROVA 25NOVEMBRE 2026.

### 8. Data di rilascio per i loro test

- Nella mail di Erik: **21/12/2026**. Allineata al «metà dicembre» del 17/11. Flavia non la cambia.

---

## Checklist

| # | Tema | Stato rispetto ai doc precedenti |
|---|------|----------------------------------|
| 1 | Appendice anche su tariffa in diminuzione | Conferma aperta |
| 2 | Nome «Appendice X al Contratto Y» ovunque, anche mail vettore | Riaperto (17/11 lo dava fatto) |
| 3 | Doppio invio solo sul contratto? | Domanda aperta; decisione 17/11 invariata |
| 4 | PEC Marcello sul contratto; PEC `vettori@` sulle appendici; OTP appendici su numero da comunicare | Nuovo |
| 5 | Editor / modifica anche delle appendici | Nuovo; supera «solo contratto» del 17/11 |
| 6 | Rifiuto documento vettore: mail + notifica portale | In locale ok. UAT fermo sul group_id e sul cookie: fix da ripubblicare |
| 7 | Una sola mail di firma a Marcello | Bug aperto (due mail, stesso link) |
| 8 | Test cliente 21/12/2026 | Data della mail Erik 23/11 |

---

## Vedi anche

- Call 17/11: `pigliacelli_briefing_sal_2026-11-17.md`
- Backlog: `attivita_modulo_2_2026-11-11.md`
- Mail 06/11 (nome appendice, doppio invio, template): `mail_cliente_osservazioni_2026-11-06.md`
- Gerarchia: `LLM_WIKI.md`
