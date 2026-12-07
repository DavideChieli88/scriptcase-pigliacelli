# Setup — Pre-invio template contratto (N1)

Flusso:
`send_magic_link_to_subvector` → **form_contratto_html_preinvio** → PDF (`nuovo_contratto_vettore` per il tipo 1, `variazione_contratto` per i tipi 2 e 3) → **blank_posiziona_firme_pdf** → **send_magic_link** (PEC).

Prerequisiti DB: `migration_n1_contratti_template_min.sql` + `migration_n1_template_scelta_contratto.sql` + `migration_n1_template_sign_boxes.sql` + `migration_n1_template_appendici.sql`.

## 1) Form — `form_contratto_html_preinvio`

1. New Application → **Form** → tabella `contratti`
2. Campi da mostrare:
   - `id` (readonly / nascosto ok)
   - `template_id` — Select  
     Lookup:
     ```sql
     SELECT id, nome
     FROM contratti_template
     WHERE attivo = 1
       AND CASE
             WHEN {tipo_contratto_id} IN (2, 3) THEN tipo_contratto_id IN (2, 3)
             ELSE tipo_contratto_id = 1
           END
     ORDER BY is_default DESC, nome ASC
     ```
   - `html_body_snapshot` — **HTML Editor** (Save HTML tags ON)
   - (opz.) virtuale `help_placeholders` — Text Area readonly
3. Nascondi il resto (file, easygn_*, stati, ecc.)
4. Where / navigazione: apertura con PK `id` = contratto
5. **Log OFF** (Insert/Update) — snapshot lungo
6. Eventi (incolla da repo):
   - onScriptInit → `form_contratto_html_preinvio_onScriptInit`
   - onLoad / onLoadAll → `form_contratto_html_preinvio_onLoad`
   - onValidate → `form_contratto_html_preinvio_onValidate`
   - onBeforeUpdate → `form_contratto_html_preinvio_onBeforeUpdate` (`sc_exec_sql('COMMIT')` prima del BeginTrans di Scriptcase)
   - onAfterUpdate → `form_contratto_html_preinvio_onAfterUpdate`
   - campo `template_id` onChange Ajax → `form_contratto_html_preinvio_template_id_onChange`
7. Label Salva: **«Salva e continua»**
8. Security: stessi gruppi di `grid_contratti`

## 2) Grid — `send_magic_link_to_subvector`

1. Action Bar: bottone **PHP** (non più Link diretto a `send_magic_link`)
2. Codice: `grid_contratti_btn_send_magic_link_to_subvector`
3. Tipi 1, 2 e 3 aprono la form. Il tipo 2/3 genera il PDF con `variazione_contratto`: il token `{{tabella_tratte}}` è il punto della tabella di sistema. Il blocco firme in calce resta nel report. Il tipo 1 usa `{{tabella_tratte}}` (Allegato A) e `{{tabella_autisti}}` (Allegato B, mezzi e autisti). Se al salvataggio manca un token richiesto, un avviso lo segnala e quella tabella va in fondo al PDF. `help_placeholders` elenca i token da copiare per quel tipo: quadro entrambe le tabelle, appendice solo tratte e `{{appendice_numero}}`.

## 3) Blank firme

Ripubblicare `blank_posiziona_firme_pdf` (supporta `next_app=send_magic_link` + pulsante **Salva e invia PEC**).

## 4) Report PDF

`nuovo_contratto_vettore` già legge `html_body_snapshot`. Nessun cambio obbligatorio se già deployato con N1.

## Smoke test

1. Contratto tipo 1 stato 1/2, template master attivo
2. Click «Invia magic link» → form pre-invio
3. Cambia template / ritocca HTML → Salva
4. Si apre editor firme sul PDF
5. Posiziona → **Salva e invia PEC** → mail come `send_magic_link`
