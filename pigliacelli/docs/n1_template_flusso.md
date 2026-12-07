# N1 — Template contratto tipo 1 (flusso)

## Cosa vuole il prodotto

1. **Template master** editabili in qualsiasi momento (`form_contratti_template`)
2. **Più di un template** (tabella `contratti_template`)
3. **Scelta del template** alla creazione del contratto quadro tipo 1
4. Sul contratto resta una **copia** (`html_body_snapshot`) così ritocchi pre-invio non sporcano il master
5. Pre-invio magic link: `send_magic_link_to_subvector` → `form_contratto_html_preinvio` → PDF → firme → `send_magic_link` (PEC)  
   Setup: [`form_contratto_html_preinvio_SETUP.md`](form_contratto_html_preinvio_SETUP.md)
6. Poi lato subvettore: review + EasyGN come oggi

## Migration

| File | Cosa |
|------|------|
| `migration_n1_contratti_template_min.sql` | Tabella + seed corto |
| `migration_n1_template_scelta_contratto.sql` | `is_default` + `contratti.template_id` + `html_body_snapshot` |
| `migration_n1_template_full_html.sql` | Stesso **testo** Word, HTML pulito (no MSO) → densità PDF ~13 pag |
| `contratto_quadro_standard_template.html` | Stesso HTML (per paste in form / rebuild) |
| `tools/build_contratto_template_html.py` | Rigenera HTML+SQL dal file Word |

Firme di default: `contratti_template.sign_boxes_json` (`migration_n1_template_sign_boxes.sql`). Si copiano su `contratti.sign_boxes_json` in creazione e al cambio template. Se nel pre-invio il testo visibile cambia rispetto al master, le coordinate di quell'invio si azzerano.

## App

| App | Ruolo |
|-----|--------|
| `grid_contratti_template` / `form_contratti_template` | CRUD master (HTML Editor) + pulsante firme di default |
| `control_nuovo_contratto_quadro` | Select **subvettore** + select **template** |
| `nuovo_contratto_quadro` | Crea contratto + salva `template_id` + copia HTML in snapshot |
| `form_contratto_html_preinvio` | Pre-invio tipo 1, 2 e 3: template + edit snapshot → PDF + firme → PEC |
| `nuovo_contratto_vettore` | PDF tipo 1: `html_body_snapshot` → template master → file Word → plain. `{{tabella_tratte}}` = Allegato A, `{{tabella_autisti}}` = Allegato B. Senza token, le tabelle restano in coda |
| `variazione_contratto` | PDF tipo 2/3: HTML sopra e sotto `{{tabella_tratte}}`; tabella e firme in calce restano nel report |

## Lookup template (campo Control)

```sql
SELECT id, nome
FROM contratti_template
WHERE attivo = 1
ORDER BY is_default DESC, nome ASC
```

Default UI: riga con `is_default = 1` (seed “Contratto standard tipo 1”).

## Placeholder

Vedi `form_contratti_template_SETUP.md`. Sostituzione in generazione PDF (step successivo).
