-- Segnaposto tabelle sul template quadro (tipo 1).
-- Non rilanciare l'ALTER di migration_n1_template_appendici.sql.
-- Aggiunge in coda solo i token mancanti, prima le tratte e poi gli autisti.
-- Gli snapshot gia copiati sui contratti non cambiano.

UPDATE contratti_template
SET html_body = CONCAT(
    html_body,
    CASE
        WHEN html_body NOT LIKE '%tabella_tratte%' THEN '<p>{{tabella_tratte}}</p>'
        ELSE ''
    END,
    CASE
        WHEN html_body NOT LIKE '%tabella_autisti%' THEN '<p>{{tabella_autisti}}</p>'
        ELSE ''
    END
)
WHERE tipo_contratto_id = 1
  AND attivo = 1
  AND (
        html_body NOT LIKE '%tabella_tratte%'
        OR html_body NOT LIKE '%tabella_autisti%'
      );
