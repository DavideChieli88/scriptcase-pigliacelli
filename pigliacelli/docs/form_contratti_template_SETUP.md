# Setup — Template contratto HTML (N1 step 1)

Obiettivo: far **modificare il contratto standard tipo 1** con HTML Editor SC.  
Migration minima: [`../migration_n1_contratti_template_min.sql`](../migration_n1_contratti_template_min.sql)

## 1) DB

```sql
-- esegui migration_n1_contratti_template_min.sql
SHOW TABLES LIKE 'contratti_template';
SELECT id, nome, attivo, LEFT(html_body, 80) FROM contratti_template;
```

Flusso completo: [`n1_template_flusso.md`](n1_template_flusso.md)  
Scelta sul contratto: `migration_n1_template_scelta_contratto.sql`

## 2) Grid — `grid_contratti_template`

1. New Application → **Grid** → tabella `contratti_template`
2. Campi visibili: `id`, `nome`, `attivo`, `is_default`, `updated_at` (nascondi `html_body` in lista)
3. Link alla form (edit / insert)
4. Filtro consigliato: `attivo` 

SQL ok:

```sql
SELECT id, nome, attivo, is_default, note, created_at, updated_at
FROM contratti_template
ORDER BY is_default DESC, attivo DESC, id ASC
```

## 3) Form — `form_contratti_template`

1. New Application → **Form** → tabella `contratti_template`
2. Campi:
   - `nome` — testo, obbligatorio
   - `tipo_contratto_id` — 1 quadro. Per le appendici un solo record con valore 2: il preinvio lo usa sia per il tipo 2 sia per il tipo 3 (`migration_n1_template_appendici.sql`)
   - `attivo` — checkbox / select 1|0
   - `is_default` — un default per il quadro (tipo 1) e un default per le appendici (tipi 2 e 3). Il record tipo 2 con default è quello proposto sia al tipo 2 sia al tipo 3.
   - `note` — testo corto (opz.)
   - **`html_body`** — tipo **HTML Editor** (Save HTML tags ON)
3. Campo virtuale **`help_placeholders`** (non DB), sopra `html_body`:
   - New Field → Virtual → nome `help_placeholders`
   - Type: **Text Area** (o Text)
   - **Readonly = Yes**
   - Label es. `Aiuto placeholder {{ }}`
4. onValidate: `form_contratti_template_onValidate`
5. onLoad / onLoadAll: `form_contratti_template_onLoad` (assegna testo a `help_placeholders`; **niente echo**)
6. onAfterInsert + onAfterUpdate: `form_contratti_template_onAfterUpdate` (un default per famiglia quadro/appendici; azzera `sign_boxes_json` se il testo è cambiato)
7. Pulsante PHP **Posiziona firme di default** (solo in update): `form_contratti_template_btn_posiziona_firme`
8. Security: stessi gruppi operatori dei contratti

Migration firme: [`../migration_n1_template_sign_boxes.sql`](../migration_n1_template_sign_boxes.sql) (`sign_boxes_json` su `contratti_template`). Ripubblicare anche `blank_posiziona_firme_pdf`.

## 3b) Control nuovo contratto — campo template

Su `control_nuovo_contratto_quadro` aggiungi campo **`template_id`** (Select):

```sql
SELECT id, nome
FROM contratti_template
WHERE attivo = 1
  AND COALESCE(tipo_contratto_id, 1) = 1
ORDER BY is_default DESC, nome ASC
```

Aggiorna onValidate con il file repo (passa `templateId` al blank).  
Aggiorna blank `nuovo_contratto_quadro` (salva `template_id` + snapshot HTML).

## 4) Placeholder → campi DB (tipo 1)

Sostituzione in `nuovo_contratto_vettore` (non in questa form).

| Placeholder nel HTML | Origine |
|----------------------|---------|
| `{{contratto_numero}}` | `contratti.id` |
| `{{anno}}` | anno corrente |
| `{{data_certa}}` | data generazione PDF (`d/m/Y`) |
| `{{vettore_ragione_sociale}}` | `subvettori.ragione_sociale` (via `getSubvectorData`) |
| `{{vettore_citta}}` | `subvettori.sede_citta` |
| `{{vettore_provincia}}` | `subvettori.sede_provincia` |
| `{{vettore_indirizzo}}` | `subvettori.indirizzo` |
| `{{vettore_civico}}` | `subvettori.civico` |
| `{{vettore_cf}}` / `{{vettore_piva}}` | (opz.; nel Word ufficiale CF/PIVA sono nel testo fisso “Codice Fiscale, P. Iva e…”) |
| `{{vettore_reg_imprese_luogo}}` | `subvettori` luogo reg. imprese |
| `{{vettore_reg_imprese_n}}` | numero reg. imprese |
| `{{vettore_rea}}` | `subvettori.rea` |
| `{{vettore_albo}}` | `subvettori_contratti.num_iscrizione_albo` → fallback `subvettori` |
| `{{rapp_nome}}` | idem COALESCE su rappresentante |
| `{{rapp_cognome}}` | |
| `{{rapp_luogo_nascita}}` | |
| `{{rapp_prov_nascita}}` | |
| `{{rapp_data_nascita}}` | (formattata `d/m/Y`) |
| `{{tabella_tratte}}` | Allegato A, elenco tratte. Non è testo: il report disegna la tabella in quel punto. Quadro e appendici |
| `{{tabella_autisti}}` | Allegato B, elenco mezzi e autisti. Solo quadro (tipo 1) |

Se manca il token richiesto, onValidate mostra un avviso (`sc_alert`) e il salvataggio prosegue: quella tabella va in fondo al PDF. Mettere i token dopo il blocco firme. Il testo tra i due finisce tra Allegato A e Allegato B.

`help_placeholders` segue `tipo_contratto_id`: tipo 1 elenca entrambe le tabelle; tipo 2 (e 3, se aperto) elenca solo `{{tabella_tratte}}` più `{{appendice_numero}}`.

**Nota SC:** nel codice PHP non scrivere letterali `{{nome}}` — ScriptCase li tratta come macro `{campo}`. Le chiavi si costruiscono a runtime (`chr(123)`…).

## 5) Firme di default

Dopo il salvataggio dell'HTML, il pulsante apre `blank_posiziona_firme_pdf` su un'anteprima del template e scrive `contratti_template.sign_boxes_json`.

Alla creazione del contratto e al cambio template quelle coordinate vengono copiate su `contratti.sign_boxes_json`. Nel pre-invio, se il testo visibile resta quello del master, restano; se lo modifichi, si azzerano.

## Menu

Voce ops: **Template contratti** → `grid_contratti_template`.

## Log SC e HTML lungo

Salvando `html_body` completo, ScriptCase Log può fallire con
`Data too long for column 'description'` su `sc_log`.

**Soluzione: non loggare questa form**
1. Form → Settings → **Log** → disattiva Insert/Update (o tutto)
2. onScriptInit: `form_contratti_template_onScriptInit` (`log` off)
