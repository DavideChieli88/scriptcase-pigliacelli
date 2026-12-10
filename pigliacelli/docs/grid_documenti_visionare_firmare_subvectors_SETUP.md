# Setup — `grid_documenti_visionare_firmare_subvectors` (inbox N2 subvettore)

Lista documenti PGL → subvettore (`modalita` visione|firma), filtrata sul **subvettore loggato**.

## SQL applicazione (già in SC)

```sql
SELECT
    id,
    tipo_documento_id,
    file,
    in_possesso,
    data_scadenza,
    login,
    subvettore_id,
    subvettore_autista_id,
    subvettore_mezzo_id,
    is_not_ok,
    stato_documento_id,
    notes,
    created_at,
    updated_at,
    easygn_workflow_id,
    easygn_file_id,
    easygn_sign_link,
    easygn_signer_ids,
    firmato_il,
    presa_visione_at,
    sign_boxes_json,
    modalita
FROM documenti
WHERE modalita IN ('visione', 'firma')
  AND subvettore_id = [subvettoreId]
  AND (
    LOWER(TRIM(COALESCE(modalita, ''))) <> 'firma'
    OR INSTR(COALESCE(sign_boxes_json, ''), 'page') > 0
  )
  AND COALESCE(stato_documento_id, 0) <> 9
```

## In ScriptCase

1. Grid **`grid_documenti_visionare_firmare_subvectors`**, connessione `pigliacelli`, security Yes.
2. Globale IN **`subvettoreId`** (Integer, default 0). Valorizzata in onScriptInit. Il filtro sui riquadri è solo nel WHERE qui sopra: non usare `sc_select_where` in onScriptInit.
3. Eventi — incolla i file repo:

| Evento / pulsante | File |
|-------------------|------|
| onScriptInit | `grid_documenti_visionare_firmare_subvectors_onScriptInit` |
| onRecord | `grid_documenti_visionare_firmare_subvectors_onRecord` |
| Action Bar `btn_apri` (PHP) | Label **Presa visione** → `download_document_file` (solo visione) |
| Action Bar `btn_anteprima` (PHP) | Label **Anteprima** → `download_document_file` (solo firma) |
| Action Bar `btn_firma` (PHP) | → `easygn_start_wf_docs` |
| Action Bar `btn_firmato` (PHP) | → `easygn_download_file` |

4. Nomi tecnici Action Bar **esatti**: `btn_apri`, `btn_anteprima`, `btn_firma`, `btn_firmato`.
5. Campi griglia utili: `id`, `modalita`, `presa_visione_at`, `firmato_il`, `subvettore_id`, `stato_documento_id`.
   **Nascondi colonna `file`** (il PDF si apre solo da `btn_apri` / `btn_firmato`).
6. Niente Nuova / Edit lato subv (solo lettura + azioni).
7. Bottoni Action Bar **PHP** (non Ajax), come `view_contract` / `sign_contract_subvettore`: solo `sc_redir(..., '_blank')`.
8. Menu group_id **2** (subvettore): voce documenti da visionare/firmare → questa grid.
9. `btn_apri` → **`download_document_file`** (stessa blank Documenti ops).  
   `btn_firma` / `btn_firmato` → `easygn_start_wf_docs` / `easygn_download_file`.  
   Security: `download_document_file` anche per **group_id=2**.

## Comportamento bottoni

| Condizione | `btn_apri` | `btn_anteprima` | `btn_firma` | `btn_firmato` |
|------------|------------|-----------------|-------------|---------------|
| visione + PDF | on (presa visione) | off | off | off |
| firma + PDF, non firmato, stato ≠ 8 | off | on (solo PDF) | on → EasyGN | off |
| firma + stato 8 (Firma rifiutata, definitivo) | off | on (solo PDF) | off | off |
| firma + `firmato_il` | off | off | off | on |
| senza PDF | off | off | off | off |

## Dipendenze

- `migration_n2_documenti_modalita.sql` / stati 4–8 (`migration_n2_stato_firma_rifiutata.sql`)
- `download_document_file` — PDF originale (`btn_apri`, come Documenti ops)
- `easygn_start_wf_docs` / `easygn_download_file` — firma / PDF firmato
