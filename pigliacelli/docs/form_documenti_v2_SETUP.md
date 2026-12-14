# Setup — fusione upload + N2 su **`form_documenti`**

I file `form_documenti_v2_*` nel repo sono la **sorgente da incollare** nell’app SC esistente **`form_documenti`** (non esiste un’app `form_documenti_v2` sul server).  
`return_app` / redirect usano sempre `form_documenti`.

## In ScriptCase (app `form_documenti`)

1. Aggiungi in layout (se mancano):
   - `modalita` (select: upload / visione / firma) — default **upload**
   - `sign_boxes_json` (nascosto ok)
   - `presa_visione_at` (readonly / nascosto ok)
2. Pulsanti PHP:
   - `btn_posiziona_firme` ← `form_documenti_v2_btn_posiziona_firme` (`return_app=form_documenti`)
   - `btn_presa_visione` ← `form_documenti_v2_btn_presa_visione`
   - `btn_save_and_send` ← `form_documenti_v2_btn_salva_invia` (PHP, label **Salva e invia**). Il Salva standard non manda la mail di firma.
3. Eventi — sostituisci con i file `form_documenti_v2_*`:

| Evento SC | File repo |
|-----------|-----------|
| onScriptInit | `form_documenti_v2_onScriptInit` |
| onLoad | `form_documenti_v2_onLoad` |
| onLoadRecord | `form_documenti_v2_onLoadRecord` |
| onBeforeInsert | `form_documenti_v2_onBeforeInsert` |
| onBeforeUpdate | `form_documenti_v2_onBeforeUpdate` |
| onAfterInsert | `form_documenti_v2_onAfterInsert` |
| onAfterUpdate | `form_documenti_v2_onAfterUpdate` |

4. Lookup `modalita`: valori `upload`, `visione`, `firma` (ENUM DB)
5. Campo **`modalita` → onChange Ajax**: `form_documenti_v2_modalita_onChange`  
   - INSERT + `upload` → nasconde `{file}`  
   - INSERT + `visione`/`firma` → mostra `{file}`  
   - UPDATE → file on
6. Campo **`tipo_documento_id` → onChange Ajax**: `form_documenti_v2_tipo_documento_id_onChange`  
   - se il tipo ha `scadenza_prefissata` (`GG-MM`, es. `30-12`), compila `data_scadenza` (anno corrente, o il successivo se quel giorno è già passato)  
   - il salvataggio la riscrive comunque in onBeforeInsert
7. Genera / deploy **`form_documenti`** + **`blank_posiziona_firme_pdf`** + `grid_documenti`

### Scadenza prefissata

- Migration: `migration_tipi_documento_scadenza_prefissata.sql` (prima degli eventi che leggono la colonna).
- Su **`form_tipi_documento`**: campo testo `scadenza_prefissata`, nullable, più onValidate `form_tipi_documento_onValidate`.
- Formato salvato e mostrato: `30-12` = 30 dicembre. Vuoto = nessuna data fissa.
- La migration mette `30-04` sulle ricevute ANGA/RENTRI e `31-01` sulla ricevuta Albo, senza sovrascrivere un valore già presente. Un valore già salvato al contrario (`12-30`, `04-30`, `01-31`) viene rimesso in giorno-mese. Il PHP non calcola più quelle date da `codice` o dal nome.

### Visibilità `file` (attesa)
| Contesto | file |
|----------|------|
| INSERT + upload | nascosto |
| INSERT + visione/firma | visibile |
| UPDATE | visibile |

### Se “Tutti i documenti” fa 404
- Menu → URL app errato o app non generata/deployata
- Ripristina voce menu su `grid_documenti` (non sulla form)

## Comportamento

| modalita | Stato con PDF | Extra |
|----------|---------------|--------|
| upload | 1 → 2 (come oggi) + mail/correzione | mail e notifica al subvettore in inserimento |
| visione | 4 → 6 (presa visione) | come upload: mail e notifica al subvettore in inserimento |
| firma | 5 → 7 (webhook) oppure 5 → 8 (rifiuto, definitivo) | Salva: niente mail. Se i riquadri sono vuoti apre il blank. **Salva e invia** (`btn_save_and_send`): mail e notifica, solo se `sign_boxes_json` ha un riquadro. Il subvettore non vede la riga finché manca quel JSON |

## Dipendenze

- `migration_n2_documenti_modalita.sql`
- `migration_n2_stati_documento.sql` (`stato_documenti` 4–7)
- `migration_n2_stato_firma_rifiutata.sql` (`stato_documenti` 8)
- `blank_posiziona_firme_pdf` **pubblicato**. Dopo Salva, se modalità firma e i riquadri sono ancora vuoti, onAfterInsert/onAfterUpdate aprono il blank (`return_app=form_documenti`). Visione e upload non aprono il blank.
- `web_hook_firma` con ramo `modalita=firma` → stato 7

### 404 dopo Salva
Se dopo save compare “Not Found”: di solito `sc_redir` verso un’app non deployata.  
Dopo Salva in modalità firma, senza riquadri, il form apre `blank_posiziona_firme_pdf`. Se compare “Not Found”, il blank non è pubblicato.
