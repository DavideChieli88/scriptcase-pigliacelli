# N2 — Stati documento

Migration: [`../migration_n2_stati_documento.sql`](../migration_n2_stati_documento.sql)  
Tabella lookup: **`stato_documenti`** (FK `documenti.stato_documento_id`).

| id | Nome | Uso |
|----|------|-----|
| 1 | In attesa di caricamento | senza PDF (upload e N2) |
| 2 | Caricato | upload subv / wizard (modalita=upload) |
| 3 | Da revisionare | correzione ops |
| 4 | Da visionare | N2 `modalita=visione` + PDF |
| 5 | Da firmare | N2 `modalita=firma` + PDF |
| 6 | Visionato | dopo presa visione |
| 7 | Firmato | dopo EasyGN / webhook (`modalita=firma`) |

## Transizioni N2

```text
(no file) 1
   +PDF visione → 4 → presa visione → 6
   +PDF firma   → 5 → EasyGN ok     → 7
```

## File runtime aggiornati

- `form_documenti_visionare_firmare_onBeforeInsert/Update`
- `form_documenti_visionare_firmare_onAfterInsert/Update`
- `form_documenti_visionare_firmare_btn_presa_visione`
- `form_documenti_onAfterUpdate` (non forza più `=2` su N2)
- `web_hook_firma` (`=7` se modalita=firma, altrimenti `=2`)
- Inbox subv: `grid_documenti_visionare_firmare_subvectors_*` + patch `easygn_start_wf_docs` (N2 firma)
- Setup: [`grid_documenti_visionare_firmare_subvectors_SETUP.md`](grid_documenti_visionare_firmare_subvectors_SETUP.md)
