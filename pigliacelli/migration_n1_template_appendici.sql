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
    '<p>Il testo sopra e sotto la tabella &egrave; modificabile. ',
    'La tabella delle tratte e il blocco firme in calce restano generati dal sistema.</p>'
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
