# N2 — Stati documento

Migration: [`../migration_n2_stati_documento.sql`](../migration_n2_stati_documento.sql)  
Stato 8: [`../migration_n2_stato_firma_rifiutata.sql`](../migration_n2_stato_firma_rifiutata.sql)  
Stato 9: [`../migration_n2_stato_bozza.sql`](../migration_n2_stato_bozza.sql)  
Tabella lookup: **`stato_documenti`** (FK `documenti.stato_documento_id`).

| id | Nome | Uso |
|----|------|-----|
| 1 | In attesa di caricamento | senza PDF (upload e N2) |
| 2 | Caricato | upload subv / wizard (modalita=upload) |
| 3 | Da revisionare | correzione ops |
| 4 | Da visionare | N2 `modalita=visione` + PDF |
| 5 | Da firmare | solo **Salva e invia** (mail e notifica). Salva, anche con i riquadri, resta 9 |
| 6 | Visionato | dopo presa visione |
| 7 | Firmato | dopo EasyGN / webhook (`modalita=firma`) |
| 8 | Firma rifiutata | EasyGN refused/rejected/declined (e stati analoghi). Il PDF resta. Stato definitivo: non si rifirma |
| 9 | Bozza | N2 `modalita=firma` + PDF, con o senza riquadri, finché non si preme Salva e invia |

## Transizioni N2

```text
(no file) 1
   +PDF visione → 4 → presa visione → 6
   +PDF firma (Salva, anche con riquadri) → 9 Bozza
   +Salva e invia (mail e notifica)       → 5 → EasyGN ok  → 7
                                               rifiuto    → 8 (definitivo)
```

Lo stato 9 è la riga `stato_documenti`. Le grid staff lo mostrano con la lookup, senza un campo etichetta. Solo **Salva e invia** porta la firma a 5. 6, 7 e 8 non vengono ribassati. Il webhook non firma una bozza: agisce solo sullo stato 5.

Il firmatario rifiuta dentro EasyGN. Non c'è un pulsante Rifiuta nel portale e non si può rimettere in firma.
Nel blank pubblicato `web_hook_firma`, `webhook_handle_documento_member_callback` e `webhook_handle_documento_procedure_callback` chiamano `webhook_mark_documento_firma_rifiutata`: solo `modalita=firma` ancora in stato 5 diventa 8.
L'inbox `grid_documenti_visionare_firmare_subvectors` ricontrolla le procedure ancora in stato 5 all'apertura.
Salvare la form non riporta 8 a 5. In inbox restano solo l'anteprima del PDF.

## File runtime aggiornati

- `form_documenti_visionare_firmare_onBeforeInsert/Update`
- `form_documenti_visionare_firmare_onAfterInsert/Update` (firma: Salva senza mail; visione: mail all'inserimento)
- `form_documenti_visionare_firmare_onLoad` + `form_documenti_visionare_firmare_modalita_onChange`
- `form_documenti_visionare_firmare_btn_salva_invia` (pulsante SC `btn_save_and_send`: mail e notifica solo se il JSON ha un riquadro)
- `form_documenti_visionare_firmare_btn_presa_visione`
- `form_documenti_onAfterUpdate` (non forza più `=2` su N2)
- `web_hook_firma` (`=7` se modalita=firma e firma ok; `=8` se rifiuto, `webhook_mark_documento_firma_rifiutata`)
- Inbox subv: `grid_documenti_visionare_firmare_subvectors_*` + patch `easygn_start_wf_docs` (N2 firma). Stato 8: niente `btn_firma`
- Elenco subv: `grid_documenti_subvectors_onRecord` / `onScriptInit` / `btn_apri` / `btn_anteprima` / `btn_firma` / `btn_firmato`. Stesse regole dell’inbox. Il subvettore non apre `blank_posiziona_firme_pdf`: i riquadri restano sullo staff. `easygn_start_wf_docs`, se il PDF è già firmato, torna su `grid_documenti_subvectors` quando `return_to` è quella grid
- Griglia staff `grid_documenti`: `view_doc` (posiziona firme, stato ≠ 8 e non firmato) e `btn_firmato` (`easygn_download_file` se firmato o stato 7). `download_file` resta il PDF originale
- Setup: [`grid_documenti_visionare_firmare_subvectors_SETUP.md`](grid_documenti_visionare_firmare_subvectors_SETUP.md)
