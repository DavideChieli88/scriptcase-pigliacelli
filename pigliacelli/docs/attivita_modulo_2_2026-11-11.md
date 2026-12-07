# Attività — MODULO 2 (11/11/2026, aggiornato 03/12)

Backlog operativo Modulo 2 (portale subvettori / contratti / documentazione).  
Riferimenti: **11/11/2026** (backlog iniziale) · **17/11/2026** (call SAL — scope NEW e stati) · **02/12/2026** (risposta Flavia) · **03/12/2026** (risposta Erik).

Cross-ref: `mail_erik_risposta_flavia_2026-12-03.md`, `mail_flavia_risposta_2026-12-02.md`, `mail_cliente_osservazioni_2026-11-06.md`, `pigliacelli_briefing_sal_2026-11-17.md`, sync tratte / SGA, EasyGN.

**Target test cliente:** 21/12/2026 (mail Erik 23/11; call 17/11: metà dicembre).

---

## BUGFIX

| # | Tema | Note | Stato 17/11 |
|---|------|------|-------------|
| B1 | Rappresentante legale non riportato su contratto in firma | PDF/firma / review / `finalize_contract_*` / `nuovo_contratto_vettore`. | Aperto (non trattato in call) |
| B2 | Sincronia tratte con SGA | `check_new_trips_fast` + lock UI/DB. | **Fatto** |
| B3 | Ricerca su tutte le grid | QA rapida + filtri avanzati; case-insensitive (Documentazione); togliere Id superfluo; operatori coerenti col tipo. | **In corso** |
| B4 | Invio link automatico firma a Marcello + sollecito | `web_hook_firma` + `resend_committente_sign_link`. | **Fatto** |
| B5 | Grid operative in dettaglio subvettore | Stesse funzioni delle grid principali. | **Fatto** (dichiarato in call) |
| B6 | N° contratto di riferimento nelle appendici | Appendice cita quadro tipo 1 (`#Q`), non id variazione. | **Fatto** |
| B7 | Denominazione appendici = “Appendice” | `Appendice X al Contratto Y` in portale, file e mail al vettore. Non Allegato A, non Contratto#. | **Riaperto 02/12** (Flavia: in alcune schermate e nella mail al vettore il nome vecchio c’è ancora) |
| B8 | Committente: solo notifiche firma | `group_id = 5` fuori scadenze doc. | **Fatto** |
| B9 | Firma Flavia (oltre Marcello) | Permessi ruolo committente a Flavia (1+C o group 5); nominativo legale da ADB. | **Da fare** (ACL) |
| B10 | Doppio invio | Mail 06/11 chiedeva di eliminarlo → call 17/11: **mantenere**. 03/12 Erik a Flavia: vale **solo per il contratto**. | **Chiuso 03/12: solo contratto** |
| B11 | Due mail di firma a Marcello | 03/12 Erik: la prima è l’invio automatico, la seconda il pulsante di sollecito. Resta la differenza di nome («subvettore» / ragione sociale), non citata nella risposta. | **Spiegato 03/12** |
| B12 | Rifiuto documento del vettore | `form_documenti` onAfterUpdate. 03/12 Erik: test interno, arrivate sia la notifica sia la mail. | **Verificato 03/12** |
| B13 | PEC e OTP distinti | Quadro: `committente_legale_email` + `committente_legale_phone`. Appendici: `committente_legale_email_appendici` + `committente_legale_phone_appendici`. Nome sempre `committente_legale_nome_completo`. Scelta sull'utente gruppo 5: `sec_users.committente_firma_ambito` (tutti / quadro / appendici). SQL `migration_committente_firma_ambito.sql`. | **In codice, da pubblicare** |
| B14 | Appendice anche se la tariffa scende | 03/12 Erik conferma la deduzione di Flavia. I job scartano solo importo nullo o ≤ 0. | **Confermato 03/12** |

---

## NEW

| # | Tema | Note | Stato 17/11 |
|---|------|------|-------------|
| N1 | Template contratto HTML editabile (+ pre-invio) | 17/11: solo contratto. 02/12: anche le appendici. 03/12 Erik: testo appendici modificabile; tabelle mezzi e autisti no. Chiede conferma. La tabella tratte non è citata in quella mail. | **Da fare** (test cliente 21/12) |
| N2 | Documenti PGL → subv (visione / firma) | Due sottosezioni Documentazione: (A) caricati dal subv; (B) inviati da PGL. Flag presa visione \| firma; se firma → upload PDF + UI riquadri (stile Collab). | **Da fare** (metà dic) |

---

## Checklist lavoro

| # | Tipo | Tema | Priorità | Stato |
|---|------|------|----------|-------|
| B2 | BUGFIX | Sync tratte ↔ SGA | — | Fatto |
| B4 | BUGFIX | Link firma auto + sollecito Marcello | — | Fatto |
| B5 | BUGFIX | Grid dettaglio subvettore | — | Fatto |
| B6 | BUGFIX | N° contratto in appendici | — | Fatto |
| B7 | BUGFIX | Label Appendice (portale + mail vettore) | Alta | Riaperto 02/12 |
| B8 | BUGFIX | Committente solo firme | — | Fatto |
| B10 | BUGFIX/DEC | Doppio invio solo sul contratto | — | Chiuso 03/12 |
| B3 | BUGFIX | QA ricerca/filtri/case/Id | Alta | In corso |
| B9 | BUGFIX | Permessi firma Flavia | Alta | Da fare |
| B1 | BUGFIX | Rapp. legale in firma | Alta | Aperto |
| N2 | NEW | Doc PGL visione/firma + box | Alta | Da fare (≤ metà dic) |
| N1 | NEW | Template HTML contratto + appendici + firme | Alta | Da fare (test 21/12) |
| B11 | BUGFIX | Due mail a Marcello (auto + sollecito) | Alta | Spiegato 03/12 |
| B12 | BUGFIX | Rifiuto doc vettore: mail + notifica | Alta | Verificato 03/12 |
| B13 | BUGFIX | PEC/OTP contratto vs appendici | Alta | In codice, da pubblicare |
| B14 | CONFERMA | Appendice su tariffa in diminuzione | — | Confermato 03/12 |

---

## Vedi anche

- Mail Erik 03/12 (risposta a Flavia): `mail_erik_risposta_flavia_2026-12-03.md`
- Mail Flavia 02/12 (risposta a Erik 23/11): `mail_flavia_risposta_2026-12-02.md`
- Call 17/11: `pigliacelli_briefing_sal_2026-11-17.md` (+ `.docx` / `.txt`)
- N1/N2 inventory app + migration: `n1_n2_app_inventory_2026-11-17.md` · `../migration_n1_n2_call_2026_11_17.sql`
- N1 step template HTML: `form_contratti_template_SETUP.md` · `../migration_n1_contratti_template_min.sql`
- Mail cliente 06/11: `mail_cliente_osservazioni_2026-11-06.md`
- Call 30/10: `pigliacelli_briefing_sal_2026-10-30.md`
- Tipi contratto / appendici / Marcello: `LLM_WIKI.md`
- Firma / EasyGN: `easygn_codici_errore.md`
