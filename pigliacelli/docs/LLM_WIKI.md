# Pigliacelli — LLM Wiki

Wiki operativa per agenti/LLM. Aggiornare quando cambiano requisiti o naming.

**Gerarchia requisiti (prevale dall’alto):**
1. `mail_marcoccia_dichiarazioni_2026-12-09.md` — Marcoccia, acquisita il 09/12. **Solo** il PDF dichiarazioni e il link portale. In coda al file c’è l’Allegato L (medico competente / sorveglianza sanitaria, art. 41 D.Lgs. 81/2008). In codice, da pubblicare: pagina Allegato L in `dichiarazioni_pdf` (ruolo fisso «rappresentante legale») e colonna `subvettori_dichiarazioni.medico_competente` (`migration_dichiarazioni_allegato_l.sql`). Sul form va aggiunto il campo omonimo. La label è «Medico competente — nome del Dott./Dott.ssa» ed è obbligatorio in `form_subvettori_dichiarazioni` onValidate. Il link di accesso si rimanda, non è sviluppo. Non tocca contratti né appendici. Fonte PDF: `dichiarazioni_con_allegato_L_2026-12-09.pdf`.
2. `mail_erik_risposta_flavia_2026-12-03.md` — risposta di Erik a Flavia, 03/12 10:45. **Chiuso:** appendice anche se la tariffa scende; doppio invio solo sul contratto. **Da fare:** rettifiche nome appendice. **Fatto in codice, da pubblicare:** campo `sec_users.committente_firma_ambito` (tutti / quadro / appendici) sugli utenti gruppo 5, più una seconda email e un secondo telefono in `sec_settings` solo per le appendici. La PEC resta per tipo di contratto (quadro = primo set, appendici = secondo set). `grid_contratti_committente` mostra a Flavia (`appendici`) solo i tipi 2 e 3; il pulsante firma e `blank_sign_committente` rifiutano il tipo fuori profilo. Il nome resta `committente_legale_nome_completo`. La coppia attuale resta sul quadro. Notifica+mail sul rifiuto documento verificate in test interno. Le due mail a Marcello = invio automatico + pulsante di sollecito, stesso testo: «già firmato da {ragione sociale}». App: `web_hook_firma` (`webhook_send_sign_link_email`), `grid_contratti` e `grid_subvettori_contratti_by_subvettore_id` sul pulsante di reinvio. Non prevale la voce del 02/12 dove dice altro (tabelle tratte).
3. `mail_flavia_risposta_2026-12-02.md` — richiesta di Flavia (acquisita il 02/12). Resta la fonte delle due PEC (`pigliacelli.marcello@pec.pigliacelli.it` sul contratto, `vettori@pec.pigliacelli.it` sulle appendici) e dell’OTP appendici ancora da comunicare. Le domande che Erik ha risposto il 03/12 non sono più aperte. Lettura interna dello stesso giorno (non prevale sulle mail): `voce_erik_2026-12-02.md`. Test cliente: **21/12**.
4. `pigliacelli_briefing_sal_2026-11-17.md` — call 17/11: **mantenere doppio invio** (il 03/12 Erik lo limita al solo contratto); label appendici data per fatta, **riaperta** dalla mail Flavia; QA griglie; NEW documenti PGL visione/firma + template contratto HTML. L’editor «solo contratto» è superato dalla mail Flavia (anche le appendici). Target metà dicembre, mail Erik 23/11: **21/12**
5. `attivita_modulo_2_2026-11-11.md` — backlog Modulo 2 (aggiornato post call 17/11)
6. `mail_cliente_osservazioni_2026-11-06.md` — Marcello=`group_id` 5 solo firme; appendici firma Marcello+Flavia; n° contratto; ~~un solo invio~~ → **rivisto 17/11: doppio invio resta**; Appendice#N; template self-service
7. `pigliacelli_briefing_sal_2026-10-30.md` — call Erik: sync anagrafica insert/update vs impianto ~100; pulsanti in basso; scadenze readonly; upload Manuale UI; ottimizzare sync tratte; UAT notifiche; punti 5–6 Flavia → martedì
8. `mail_flavia_prova_2026-10-29.md` — sync≠tratta, toolbar wizard, scadenze ANGA/RENTRI/Albo readonly, Manuale in firma, campanella fine wizard, Doc/Tratte PGL, preview+invio contratto; note su cosa non torna
9. `mail_flavia_prova_2026-10-19.md` — PEC, assicurazione mezzo, Albo Gestori e ricevuta ANGA al 30 aprile sono nel codice; restano date passate, scadenze obbligatorie, documenti autista in DOCUMENTAZIONE, tendine PGL
10. `pigliacelli_briefing_sal_2026-10-21.md` — tariffa cliente da `T2ViaggiClienti.IMPORTO_TOTALE`, prova Sgam 99001, prezzo unitario vs totale viaggio; sola lettura documenti, invio per correzione, niente modifica dopo la firma
11. `pigliacelli_briefing_sal_2026-10-13.md` — vista contratto, review solo tratte, modale rappresentante, griglia documenti, blocco wizard
12. `pigliacelli_briefing_sal_2026-09-30.md` — test wizard, sync SGA spezzata, firma contratti solo tratte
13. `pigliacelli_briefing_sal_2026-09-28.md` — fix wizard; ANGA/RENTRI: flag sul mezzo, file nello step documenti
14. `chiarimento_anga_rentri_2026-09-17.md` — nomi, cardinalità, scadenze (dove i file si caricano prevale il 28/09)
15. `pigliacelli_briefing_sal_2026-09-16.md`
16. `pigliacelli_briefing_sal_2026-07-21.md`
17. `requisiti_pigliacelli_validazione_2026-07.md`
18. `docs_elenco_documenti_subvettori.md` · `modello_flag_documenti.md`

---

## Cos’è il repo

- Path: `pigliacelli/` (altri folder root = progetti non correlati).
- **Non** è un’app PHP stand-alone: snippet da incollare in **Scriptcase** (eventi form/grid, blank `onExecute`, report PDF, SQL).
- Stack: Scriptcase + MySQL `pigliacelli` + PDO SQL Server **SGA** + **EasyGN** + SMTP.
- Config runtime: `sec_settings`. Utenti subvettore: `sec_users` **group 2** (operatori 1/3).

**Ignorare:** `old_files/`, `docs/_tmp*`, stub `get_invoices` root (0 byte). Produzione = varianti `*_basevettori` (+ `_v2` / `_credenziali`).

---

## Dominio

Portale **sub-vettori** (trasporto):

| Area | Cosa |
|------|------|
| FASE 1 onboarding | Wizard: anagrafica → autisti → mezzi → upload doc → firma “verdi” EasyGN → invio attivazione |
| Contratti SGA | Job tratte → tipo **1** Quadro+All.A (`nuovo_contratto_vettore`); **2**/**3** = **appendici** (`variazione_contratto`: nuove tratte / variazione tariffe) |
| Revisione+firma | Magic link PEC → form → PDF → EasyGN duale → `web_hook_firma` |
| Documenti | Tipi, possesso/readonly, alert scadenze; flag ANGA sul mezzo, file ANGA/RENTRI nello step documenti |
| Modulo 1 | Fatture Zucchetti, DDT webhook, sync società/fornitori/ordini |

Tabelle chiave: `subvettori`, `contratti`, `subvettori_contratti`, `tratte`, `contratti_tratte`, `documenti`, `tipi_documento`, `subvettori_autisti`, `subvettori_mezzi`, `sec_users`.

---

## Naming file → Scriptcase

| Pattern | Significato |
|---------|-------------|
| `form_<entità>_on<Evento>` | Evento form (`onLoad`, `onValidate`, `onAfterInsert`, …) |
| `form_*_wizard_*` | Step onboarding |
| `grid_*_onRecord` / `_btn_*` | Grid riga / Action Ajax |
| `blank_*` o job senza prefisso | Blank **`onExecute`** |
| `*_basevettori` / `_v2` / `_credenziali` | T2BaseVettori; allegato A arricchito; mail credenziali |
| `web_hook_*` / `webhook_simulate_*` | Callback reali vs UAT |
| `migration_*.sql` | DDL/DML |

---

## Catalogo rapido per dominio

**Sync SGA:** `insert_new_subvectors_basevettori` (T0, viaggi≥2024) → `upsert_subvectors_basevettori` (incrementale su `sync_date_subvettori`); `insert_new_trips_*`, `check_new_trips_nuovo_contratto_basevettori[_v2|_credenziali]`, `sync_subvettori_pec_da_sga`, `backfill_tratte_allegato_basevettori`

**PDF/firma:** `nuovo_contratto_vettore`, `variazione_contratto`, `finalize_contract_subvector[_v2]`, `easygn_start_wf[.php|_auto|_docs]`, `web_hook_firma`, `start_contract_sign_after_review` — codici errore API: `docs/easygn_codici_errore.md`

**Auth:** `send_magic_link[_credenziali]`, `send_credenziali_subvettori_batch`, `form_subvettori_contratti_magic_link_review_*`, `app_menu_onLoad`

**Wizard:** `blank_wizard_landing`, `form_subvettori_starting_wizard_*`, `*_autisti_wizard_*`, `form_subvettori_mezzi_*`, `form_documenti_wizard_*`, `grid_documenti_to_sign_wizard_*`, `generate_doc_to_sign`, `dichiarazioni_pdf`

**Documenti:** `form_documenti_on*`, `docs_multi_select`, `send_doc_expiry_alerts`, `download_document_file`, `grid_documenti_subvectors_*` (presa visione / firma sull’elenco subvettore)

**Modulo 1:** `modulo_1/get_invoices*`, `web_hook_ddt`, `upsert_societa_and_fornitori`, `upsert_ordini_sga`

---

## Flussi principali

### Contratto SGA → firma
```
check_new_trips_fast → contratti tipo 1/2/3 (stato Da inviare; tipo 1 = viaggi della finestra, niente storico 2024)
  UAT senza SGA: webhook_simulate_check_new_trips (stesse regole di check_new_trips_fast)
  → grid_contratti send_magic_link_to_subvector → form_contratto_html_preinvio → PDF → blank_posiziona_firme_pdf
  → send_magic_link (PEC subvettore se smtp_api_pec è valorizzato)
  → form magic_link_review → Compilato
  → finalize / start_contract_sign_after_review
  → PDF + easygn_start_wf (mail solo subvettore)
  → web_hook_firma member done subv → Attesa firma committente + mail auto link al committente (smtp_api_pec se valorizzato)
  → sollecito opzionale: grid_contratti resend_committente_sign_link (stesso profilo PEC)
  → web_hook_firma procedure done → Completato
```
Stati tipici: Da inviare → Inviato → Compilato → Attesa firma sub → Attesa firma committente → Completato | Rifiutato.

### Onboarding FASE 1
```
credenziali → login group 2, wizard_complete=0
  → wizard 1–5 → EasyGN doc verdi → Invio attivazione → wizard_complete=1
```

### Documenti flag (`modello_flag_documenti.md`)
- `tipi_documento`: `is_readonly`, `flag_possesso`, `tipo_collegato_id` (no `tipo_padre_id`), `codice` (`migration_tipi_documento_codice.sql`: un codice minuscolo con `_` per ogni tipo esistente, unique). `scadenza_prefissata` (`migration_tipi_documento_scadenza_prefissata.sql`) è opzionale, `CHAR(5)` `GG-MM` (`30-12` = 30 dicembre; non è il `MM-DD` di `tipi_documento_alert.fixed_md`). La migration scrive `30-04` sulle ricevute ANGA/RENTRI e `31-01` sulla ricevuta Albo, solo se il campo è ancora vuoto, e rimette in giorno-mese un valore già salvato al contrario. Il PHP di `form_documenti` e del wizard non ha più quelle date nel codice: se il campo è valorizzato, in creazione scrive `documenti.data_scadenza` su quel giorno-mese (anno corrente se la data è ancora avanti, altrimenti l'anno dopo). Il subvettore non la sposta (onValidate, onBeforeUpdate, onScriptInit). Sul form va il campo e `form_tipi_documento_onValidate`. Il select tipo ha onChange Ajax `form_documenti_v2_tipo_documento_id_onChange`. Lo wizard riempie le date vuote allo stesso modo. `form_tipi_documento` onAfterInsert, se `codice` è vuoto, lo ricava dal nome (slug univoco). Un codice già scritto non si tocca. Il PHP decide sul `codice` (scadenze fisse, CQC, ANGA/RENTRI, certificati, dichiarazione, manuale). Se `codice` è vuoto, resta il confronto sul `nome`. `template_pdf` e `sign_boxes_json` (`migration_tipi_documento_template_pdf.sql`) sono il PDF master dello step 6 per `manuale_vettore`, `informativa_privacy` e `codice_etico_231`. Se il file c'è, `manuale_vettore` e `placeholder_docs_firma` servono quello e, per i due da firmare, copiano i riquadri su `documenti` e azzerano `easygn_sign_link`. Senza file resta il PDF statico o il placeholder. Le dichiarazioni non passano di qui. Gli slot step 6 (`is_readonly=1`) nascono `visione` sul manuale (stato 4, dopo Apri 6) e `firma` sugli altri (stato 1, dopo il PDF 5, dopo la firma 7). `easygn_start_wf_docs` non applica i vincoli N2 né sposta il ritorno se `is_readonly=1`. `is_readonly` di questi tre tipi deve restare 1: se il salvataggio del template lo mette a 0, Apri e Firma escono senza aprire il report.
- `documenti` (previsti): `in_possesso`, `presa_visione_at`, `documento_padre_id`
- UI: `is_readonly=0` caricare / `=1` visionare
- **N1/N2 call 17/11:** `n1_n2_app_inventory_2026-11-17.md` + `migration_n1_n2_call_2026_11_17.sql` (`origine`/`modalita`/`sign_boxes_json`, `contratti_template`)
- **Firma rifiutata:** `stato_documenti` id 8 (`migration_n2_stato_firma_rifiutata.sql`). EasyGN refused/rejected/declined → 8, PDF conservato. Stato definitivo: niente nuova firma. Dettaglio: `n2_stati_documento.md`
- **form_documenti** modalità firma: Salva non manda mail. Se `sign_boxes_json` è vuoto, onAfterInsert/onAfterUpdate aprono `blank_posiziona_firme_pdf` (`return_app=form_documenti`). Esci dal blank riapre quel record (`nmgp_parms` sull'id): senza id la form mostra il documento rimasto in sessione e **Salva e invia** non compare. **Salva e invia** (`btn_save_and_send`, file `form_documenti_v2_btn_salva_invia`) manda mail e notifica solo se il JSON ha un riquadro, poi salva il form. Sul blank, il pulsante **Salva e invia** dei documenti (`mode=invia`) dopo mail e notifica apre `grid_documenti`. Salva coordinate, Esci e Salva e invia PEC dei contratti restano come prima. Visione e upload restano con la mail all'inserimento. Lo stesso schema è su `form_documenti_visionare_firmare` (`form_documenti_visionare_firmare_btn_salva_invia`, onLoad e onChange di `modalita`; onAfterInsert manda la mail solo per la visione). Anche lì il blank torna sulla form (`return_app=form_documenti_visionare_firmare`), e il blank si riapre se nel JSON non c'è `page`. Il subvettore non vede una firma senza riquadri: la condizione sta nel WHERE delle due grid (`grid_documenti_subvectors` e `grid_documenti_visionare_firmare_subvectors`). Salva, anche con i riquadri, lascia `stato_documenti` id 9 (**Bozza**). Lo stato 5 (**Da firmare**) lo scrive solo **Salva e invia**, insieme a mail e notifica. Le grid `grid_documenti_subvectors` e `grid_documenti_visionare_firmare_subvectors` escludono lo stato 9 (Bozza) nel WHERE. Firmato e Firma rifiutata restano in lista. Il pulsante Firma compare solo sullo stato 5. Le grid staff usano la lookup su `stato_documento_id`, senza etichetta. Nel blank, **Salva e invia** (`mode=invia`) manda la stessa mail e notifica e scrive l'esito nel banner. Sulla form, `btn_save_and_send` fa `sc_alert` con l'esito prima di salvare. `sc_select_where` su queste SQL accoda il filtro senza `AND` e la SELECT va in errore. La campanella dei documenti (`sc_send_notification`) ha `link` con il solo nome app: `grid_documenti` per gli operatori, `grid_documenti_subvectors` per il subvettore. Un percorso o un URL interno lo tratta come indirizzo esterno e dà Not Found. Un `https://` vale solo per un sito esterno. Contratti e wizard restano senza link.
- **grid_documenti** (staff): `download_file` è il PDF originale e si nasconde se lo stato è Firmato. `view_doc` (Posiziona firme) apre `blank_posiziona_firme_pdf` con `return_app=grid_documenti` se modalità firma, c’è il PDF, non è firmato e lo stato non è 8. Su Firmato resta solo `btn_firmato` → `easygn_download_file`. Stessa regola su `grid_documenti_visionare_firmare`: Da firmare mostra `view_doc`, Firmato solo `btn_firmato`. onRecord: `grid_documenti_onRecord`, `grid_documenti_visionare_firmare_onRecord` e `grid_documenti_by_subvettore_id_onRecord` (stessa regola sul dettaglio subvettore).
- **grid_documenti_subvectors** (subvettore, tutti i suoi documenti): carica come prima, prende visione e firma su EasyGN. Su `form_documenti` onLoad (`form_documenti_v2_onLoad`) il group 2 apre in sola lettura i record `firma` e `visione`. L'upload resta modificabile. Non vede i riquadri: niente `view_doc` e niente `blank_posiziona_firme_pdf` (quelli restano su `grid_documenti` staff). onRecord `grid_documenti_subvectors_onRecord`. Pulsanti PHP: `btn_apri` (visione), `btn_anteprima` (solo il PDF) + `btn_firma` (firma, PDF, non firmato, stato ≠ 8), `btn_firmato` se firmato. Stato 8: solo anteprima. Upload: i quattro pulsanti restano nascosti. Ritorno EasyGN `return_to=grid_documenti_subvectors`. L’inbox `grid_documenti_visionare_firmare_subvectors` resta.
- **Firme default template:** `migration_n1_template_sign_boxes.sql` → `contratti_template.sign_boxes_json`. Pulsante `form_contratti_template_btn_posiziona_firme`. Copia sul contratto; azzerate sull'invio se il testo cambia (`form_contratto_html_preinvio` onAfterUpdate)
- **Appendici editabili:** `migration_n1_template_appendici.sql` aggiunge `contratti_template.tipo_contratto_id`. Un solo master (tipo 2, id 5 Appendice standard, is_default=1) vale per le appendici 2 e 3; il quadro resta tipo 1 e tiene il proprio default. L'invio di tipo 2/3 apre `form_contratto_html_preinvio` e poi `variazione_contratto`. Nel HTML, `{{tabella_tratte}}` è la tabella di sistema. Le firme sono solo quelle scritte nel template, nel punto in cui stanno nell'editor. Il report non aggiunge Veroli, IL COMMITTENTE o IL VETTORE. Senza snapshot il PDF appendice resta quello di prima.
- **Tabelle nel quadro:** in `nuovo_contratto_vettore`, `{{tabella_tratte}}` è l'Allegato A e `{{tabella_autisti}}` è l'Allegato B (mezzi e autisti). Il corpo prima di `{{tabella_tratte}}` resta compatto. L'ultimo paragrafo chiuso prima di `{{tabella_tratte}}` va in cima alla pagina dell'Allegato A. La tabella firme (COMMITTENTE) tra i due token resta sotto l'Allegato A. Solo un testo che non è una firma va in cima all'Allegato B; lo stesso se `{{tabella_autisti}}` sta nello stesso paragrafo di quel testo. Senza token la tabella va in fondo, come prima. Le firme del quadro sono solo quelle scritte nel template: il report non aggiunge COMMITTENTE, VETTORE né le barre. L'Allegato A non aggiunge più il footer fisso IL COMMITTENTE / IL VETTORE. Al salvataggio del template (`form_contratti_template` onValidate) e del pre-invio (`form_contratto_html_preinvio` onValidate), se manca il token richiesto il salvataggio si ferma. Un PDF già salvato senza token mette ancora la tabella in fondo. Tipo 2/3 richiede solo `{{tabella_tratte}}`. `help_placeholders` (onLoad di `form_contratti_template` e `form_contratto_html_preinvio`) elenca i token da copiare: sul quadro entrambe le tabelle, sull'appendice solo `{{tabella_tratte}}` e `{{appendice_numero}}`. L'anteprima firme del template (`blank_posiziona_firme_pdf`) sul quadro toglie i token e disegna le griglie vuote in quel punto. Sull'appendice (tipo 2/3) non disegna il riquadro della data certa: testo, tabella tratte, firme in calce, come `variazione_contratto`.
- **EasyGN contratto:** `easygn_start_wf` e `easygn_start_wf_auto` usano prima `contratti.sign_boxes_json` (editor pre-invio). Il Subject `EGN_SIGN` del PDF resta solo se quella colonna è vuota. L'editor e l'invio misurano ogni pagina del PDF (allegato A/B orizzontale 297×210). I riquadri salvati prima (version 1, tutto misurato come A4 verticale) vengono ricalibrati sulle pagine orizzontali.

### ANGA/RENTRI (call 28/09 — prevale sul “per mezzo” del 16/09)
- I **radio** cat. 1/4/5 restano sul mezzo. Gli **upload** ANGA e RENTRI no.
- Step documenti, un record aziendale (mezzo e autista vuoti) per l’**unione** delle categorie: una autorizzazione e una ricevuta per ogni categoria presente su almeno un mezzo.
- Se c’è almeno una categoria: **una** iscrizione RENTRI e **una** ricevuta RENTRI.
- File e data di scadenza li mette il subvettore in quello step. Non cancella le righe.
- Dettaglio: `pigliacelli_briefing_sal_2026-09-28.md`. Nomi e matrice storica: `chiarimento_anga_rentri_2026-09-17.md`.

---

## Decisioni SAL 16/09 (P0/P1)

- ANGA/cat./carta circolazione su **mezzo**, non autista. Call **28/09**: i radio restano sul mezzo; i file ANGA/RENTRI vanno nello step documenti.
- Tipo veicolo: select **Trattore | Semirimorchio** (un record = una targa)
- Autista↔mezzo **facoltativa**
- Scadenza obbligatoria al caricamento doc autisti
- Allegato F: flusso **annuale** + storico (P2)
- Presa visione: log data/ora (no timestamp a pagamento)
- PDF 231/etico/manuale/privacy: placeholder fino a ott–nov cliente
- Credenziali: invio su azione operatore (non auto all’import SGA), salvo job batch dove previsto

---

## Scriptcase — regole di lavoro

Rif. ufficiali: [Events](https://www.scriptcase.net/docs/en_us/v9/manual/06-applications/10-menu-application/06-menu-events/01-general-overview/), [Blank onExecute](https://www.scriptcase.net/docs/en_us/v9/manual/06-applications/09-blank-application/01-blank-on-execute/), [Macros](https://www.scriptcase.net/docs/en_us/v9/manual/14-macros/02-macros/), [Variables](https://www.scriptcase.net/docs/en_us/v9/manual/03-knowing-scriptcase/09-scriptcase-variables/).

- Form lifecycle: `onApplicationInit` → `onScriptInit` → `onLoad` → `onValidate` → `onBefore/AfterInsert|Update|Delete`
- Blank: solo `onExecute` (job/webhook)
- Globali: `[nome]` (Session/GET/POST). Campi: `{campo}`
- Wizard navigazione: identificativo subvettore = globale `[subvettoreId]` (fallback: `sec_users.subvettore_id` da `[usr_login]`). **Non** usare `$_SESSION['wizard_subvettore_id']`. `form_subvettori` (onBeforeUpdate e onAfterInsert), se `wizard_complete` è 0 e `wizard_step` è 0 o assente, lo scrive a 1. Lo 0 insieme a `wizard_complete` 1 resta la chiusura.
- Apertura/firma di un documento (`generate_doc_to_sign`, `dichiarazioni_pdf`, `placeholder_docs_firma`, `manuale_vettore`): fonte di verità = `documenti.subvettore_id` del `documentoId`. Il globale `[subvector]` resta sporco sull’ultimo vettore aperto e non deve vincere sul documento
- Macro tipiche: `sc_lookup`, `sc_exec_sql`, `sc_redir`, `sc_error_message`, `sc_ajax_*`
- Non usare `[ ]` come identifier SQL (conflitto con globali) → preferire `"`
- Modifiche: editare lo snippet in repo; indicare **app + evento** Scriptcase di destinazione
- Non reinventare da `old_files` se esiste variante `*_basevettori`

---

## Troubleshooting UI

| Sintomo | Causa | Fix |
|---------|-------|-----|
| 2× **Chiudi** in modale wizard | Exit SC nativo duplicato (`#sc_b_sai_t`) | Togliere Exit; pulsante **JavaScript** `btn_chiudi_modale` con body `wizChiudiModale();` + JS method `wizard_btn_chiudi_modale.js`. onLoad: exit/sair/back OFF, btn ON solo in modale. `sc_exit` / `scBtnFn_sys_format_sai` non usabili qui |
| Campi ANGA visibili in modale mezzi con tutti i `has_cat=0` | `onLoad` assegnava `{anga_cat_*}` / `{ricevuta_anga_*}` **dopo** `sc_field_display('off')` → SC riaccende il Document | Preload ANGA/RENTRI solo se flag=1; `sc_field_display` in fondo all'onLoad. Radio: Reload ON. |
| Grid verdi non si aggiorna dopo firma EasyGN | Timeout sul click Ajax muoiono (SC rerenderizza la grid) | `easygn_start_wf_docs` (stessa origine, opener vivo) fa `opener.setTimeout(location.reload)` poi va su EasyGN. `onRecord` legge `firmato_il` da DB |

## Come aggiornare questa wiki

Quando chiudi un task rilevante: aggiorna la sezione interessata + data in coda. Non duplicare interi briefing: linka il file fonte.

*Ultimo aggiornamento: 2026-12-16. Uno stato già superato sui pulsanti aperti da `grid_subvettori_contratti_by_subvector_id` torna su quella grid (`[contratti_return_app]`), non su `grid_contratti`. Il nome con `subvettore` non esiste in Scriptcase e il redirect dà Not Found. L'Esci di `blank_posiziona_firme_pdf` usa `return_app` scritto da `form_contratto_html_preinvio` onAfterUpdate. Il pulsante `send_magic_link_to_subvector` di quella grid è `grid_subvettori_contratti_by_subvettore_id_btn_send_magic_link_to_subvector`: se lo stato è già oltre 2 fa `sc_redir` sulla stessa grid. Il reinvio committente è `grid_subvettori_contratti_by_subvettore_id_btn_reinvia_mail_committente`. Su `grid_dichiarazioni_subvettore` onRecord lo stato firmata nasconde Modifica (`update`). In produzione i contratti li crea `check_new_trips_fast`: tipo 1 solo se non ci sono tratte né un quadro, con i viaggi della finestra; tipo 2 e 3 se le tratte o il tipo 1 ci sono già. `webhook_simulate_check_new_trips` usa la stessa regola. La risposta punta a `form_contratto_html_preinvio`. * 2026-12-15. `smtp_api_pec` (profilo API Scriptcase, prova `ionos_pec_test`) vale solo per tre invii: `send_magic_link` alla PEC del subvettore, `web_hook_firma` `webhook_send_sign_link_email` (link di firma al committente) e i due pulsanti `resend_committente_sign_link`. Vuoto = SMTP custom. «Contratto completato», credenziali e avvisi operatori restano su `smtp_api` custom. * 2026-12-14. Step 6: manuale `visione`, gli altri verdi `firma`; stati 4/6 e 5/7. `manuale_vettore`, se la modalità è visione, salva lo stato 6: prima rimetteva 2. La griglia step 6 riallinea a 6 un manuale già visionato rimasto Caricato. Mail e rinnovo scadenza includono lo stato 7. Rinnovo dichiarazione in `send_doc_expiry_alerts`: il documento della bozza anno+1 ha `data_scadenza` = scadenza della firmata + 1 anno; il PDF no, lo scrive `dichiarazioni_pdf` alla firma. `tipi_documento.scadenza_prefissata` è GG-MM (`30-12`): la migration scrive `30-04` e `31-01` sulle ricevute e rimette in giorno-mese un valore salvato al contrario. * Blank documenti: Salva e invia torna su `grid_documenti`. Campanella documenti: link alla grid operatori o subvettore. * Step 6: se `tipi_documento.template_pdf` è valorizzato, manuale e placeholder usano quel PDF e le firme del tipo. * Su `form_documenti_visionare_firmare` la firma si salva senza mail; Salva e invia parte solo con i riquadri. Mail Marcoccia: Allegato L in coda alle dichiarazioni (`mail_marcoccia_dichiarazioni_2026-12-09.md`); risposta 16:17, medico = nome e cognome, qualità = Rappresentante Legale. Da aggiungere in `dichiarazioni_pdf`. Il link portale si rimanda a parte.*
