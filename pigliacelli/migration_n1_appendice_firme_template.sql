-- Appendice standard = contratti_template.id 5.
-- Accoda le firme dopo il testo gia presente. Se le rilanci, sostituisce
-- solo il blocco firme e non duplica il corpo.

UPDATE contratti_template
SET html_body = CONCAT(
    CASE
        WHEN LOCATE('<p>Veroli', html_body) > 0
            THEN TRIM(SUBSTRING(html_body, 1, LOCATE('<p>Veroli', html_body) - 1))
        WHEN LOCATE('<p>IL COMMITTENTE', html_body) > 0
            THEN TRIM(SUBSTRING(html_body, 1, LOCATE('<p>IL COMMITTENTE', html_body) - 1))
        WHEN LOCATE('<table', html_body) > 0
             AND LOCATE('COMMITTENTE', html_body) > LOCATE('<table', html_body)
            THEN TRIM(SUBSTRING(html_body, 1, LOCATE('<table', html_body) - 1))
        ELSE html_body
    END,
    '<table cellpadding="1" cellspacing="0" border="0" width="100%"><tr>',
    '<td width="70"><font size="13"><b>Veroli,</b></font></td>',
    '<td width="90" align="center" border="1"><font size="12"><b>{{data_certa}}</b></font></td>',
    '<td></td></tr></table>',
    '<table cellpadding="2" cellspacing="0" border="0" width="100%">',
    '<tr><td width="70%" align="left"><font size="13"><b>IL COMMITTENTE</b></font></td>',
    '<td width="30%" align="right"><font size="13"><b>IL VETTORE</b></font></td></tr>',
    '<tr><td align="left"><font size="12"><b>Autotrasporti Pigliacelli SpA</b></font></td><td></td></tr>',
    '</table>'
)
WHERE id = 5;

-- Default delle appendici: vale per i contratti tipo 2 e tipo 3.
-- Non toglie il default dei template quadro (tipo 1).
UPDATE contratti_template
SET is_default = 0
WHERE tipo_contratto_id IN (2, 3)
  AND id <> 5;

UPDATE contratti_template
SET is_default = 1
WHERE id = 5;
