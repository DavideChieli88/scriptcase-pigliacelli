-- UAT: campi di tipi_documento presenti su DEV e assenti nel dump UAT del 14/12/2026.
-- Eseguire sul database UAT. Si può rilanciare: le colonne si aggiungono solo se mancano
-- e gli UPDATE non sovrascrivono una scadenza già scritta.
-- I PDF e i riquadri restano NULL: si caricano dal form dei tipi, non da questa query.

ALTER TABLE `tipi_documento`
  ADD COLUMN IF NOT EXISTS `scadenza_prefissata` CHAR(5) NULL DEFAULT NULL
    COMMENT 'GG-MM. NULL se il tipo non ha un giorno-mese fisso'
    AFTER `codice`;

ALTER TABLE `tipi_documento`
  ADD COLUMN IF NOT EXISTS `template_pdf` VARCHAR(255) NULL DEFAULT NULL
    COMMENT 'PDF master wizard step 6. NULL se il tipo non ha un file caricato'
    AFTER `scadenza_prefissata`;

ALTER TABLE `tipi_documento`
  ADD COLUMN IF NOT EXISTS `sign_boxes_json` LONGTEXT NULL
    COMMENT 'Riquadri firma del PDF master. NULL se il tipo non si firma'
    AFTER `template_pdf`;

UPDATE `tipi_documento`
SET `scadenza_prefissata` = CONCAT(
    SUBSTRING(`scadenza_prefissata`, 4, 2),
    '-',
    SUBSTRING(`scadenza_prefissata`, 1, 2)
)
WHERE `scadenza_prefissata` REGEXP '^(0[1-9]|1[0-2])-(1[3-9]|2[0-9]|3[01])$';

UPDATE `tipi_documento`
SET `scadenza_prefissata` = '30-04'
WHERE (`scadenza_prefissata` IS NULL OR `scadenza_prefissata` = '')
  AND (
        `codice` LIKE 'anga_ricevuta%'
     OR `codice` LIKE 'rentri_ricevuta%'
  );

UPDATE `tipi_documento`
SET `scadenza_prefissata` = '31-01'
WHERE (`scadenza_prefissata` IS NULL OR `scadenza_prefissata` = '')
  AND `codice` LIKE 'albo_ricevuta%';

SELECT `id`, `codice`, `nome`, `scadenza_prefissata`, `template_pdf`
FROM `tipi_documento`
WHERE `codice` LIKE 'anga_ricevuta%'
   OR `codice` LIKE 'rentri_ricevuta%'
   OR `codice` LIKE 'albo_ricevuta%'
   OR `codice` IN ('manuale_vettore', 'informativa_privacy', 'codice_etico_231')
ORDER BY `id`;
