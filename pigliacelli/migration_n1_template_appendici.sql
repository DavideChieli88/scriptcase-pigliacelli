-- ============================================================
-- Appendici tipo 2 e 3: template HTML editabile
-- Prerequisito: contratti_template + contratti.html_body_snapshot
--
-- CHECK prima:
--   SHOW COLUMNS FROM contratti_template LIKE 'tipo_contratto_id';
-- ============================================================

ALTER TABLE `contratti_template`
  ADD COLUMN `tipo_contratto_id` TINYINT UNSIGNED NOT NULL DEFAULT 1
    COMMENT '1 quadro, 2 nuove tratte, 3 modifica tariffe'
    AFTER `nome`;

ALTER TABLE `contratti_template`
  ADD INDEX `idx_contratti_template_tipo` (`tipo_contratto_id`, `attivo`);

-- Un solo master per le appendici. tipo_contratto_id = 2 è il segnaposto:
-- il preinvio lo propone sia al tipo 2 sia al tipo 3.
INSERT INTO `contratti_template` (`nome`, `tipo_contratto_id`, `html_body`, `attivo`, `is_default`, `note`)
SELECT
  'Appendice standard',
  2,
  CONCAT(
    '<p><strong>APPENDICE N&deg; {{appendice_numero}} ALL&rsquo;ALLEGATO A DEL</strong><br>',
    'Contratto di trasporto n&deg; {{contratto_numero}}/{{anno}} del {{data_certa}} ',
    'tra Aut.ti Pigliacelli S.p.A. e {{vettore_ragione_sociale}}.</p>',
    '<p>Con la presente appendice si aggiornano le tratte di seguito indicate, ',
    'alle condizioni economiche riportate in tabella.</p>',
    '<p>{{tabella_tratte}}</p>',
    '<table cellpadding="1" cellspacing="0" border="0" width="100%"><tr>',
    '<td width="70"><font size="13"><b>Veroli,</b></font></td>',
    '<td width="90" align="center" border="1"><font size="12"><b>{{data_certa}}</b></font></td>',
    '<td></td></tr></table>',
    '<table cellpadding="2" cellspacing="0" border="0" width="100%">',
    '<tr><td width="70%" align="left"><font size="13"><b>IL COMMITTENTE</b></font></td>',
    '<td width="30%" align="right"><font size="13"><b>IL VETTORE</b></font></td></tr>',
    '<tr><td align="left"><font size="12"><b>Autotrasporti Pigliacelli SpA</b></font></td><td></td></tr>',
    '</table>'
  ),
  1,
  1,
  'Unico template appendici (tipi 2 e 3). Non togliere {{tabella_tratte}}.'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM `contratti_template` WHERE `tipo_contratto_id` IN (2, 3) LIMIT 1
);

-- Gia eseguito l'ALTER e ci sono due appendici (tipo 2 e tipo 3):
-- tieni il tipo 2, sposta i contratti che puntano al tipo 3, disattiva il tipo 3.
UPDATE `contratti` c
INNER JOIN `contratti_template` src
  ON src.id = c.template_id AND src.tipo_contratto_id = 3
INNER JOIN (
  SELECT id
  FROM `contratti_template`
  WHERE tipo_contratto_id = 2 AND attivo = 1
  ORDER BY is_default DESC, id ASC
  LIMIT 1
) dst
  ON 1 = 1
SET c.template_id = dst.id;

UPDATE `contratti_template`
SET nome = 'Appendice standard',
    html_body = REPLACE(html_body, 'si integrano le tratte', 'si aggiornano le tratte')
WHERE tipo_contratto_id = 2
  AND attivo = 1;

UPDATE `contratti_template`
SET attivo = 0,
    is_default = 0
WHERE tipo_contratto_id = 3;


