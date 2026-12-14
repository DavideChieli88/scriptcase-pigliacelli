-- tipi_documento.scadenza_prefissata: giorno-mese fisso, opzionale.
-- CHAR(5) GG-MM, come in form (30-12 = 30 dicembre). NULL = nessuna scadenza fissa.
-- tipi_documento_alert.fixed_md resta MM-DD: qui il formato è l'opposto.
-- Se è valorizzata, in creazione del documento (form_documenti) diventa
-- documenti.data_scadenza: quell'anno se la data è ancora avanti, altrimenti l'anno dopo.
-- Il PHP non ha più date fisse per codice o nome: legge solo questa colonna.
--
-- Se la colonna esiste già, non rieseguire l'ALTER.
-- Gli UPDATE sotto si possono rieseguire: non toccano un valore già scritto.
-- Sul form Scriptcase form_tipi_documento va aggiunto il campo (testo, nullable)
-- e l'evento onValidate da form_tipi_documento_onValidate.

ALTER TABLE `tipi_documento`
  ADD COLUMN `scadenza_prefissata` CHAR(5) NULL DEFAULT NULL
    COMMENT 'GG-MM. NULL se il tipo non ha un giorno-mese fisso'
    AFTER `codice`;

-- Valori già salvati come mese-giorno (12-30, 04-30, 01-31) tornano giorno-mese.
-- Il giorno in seconda posizione è > 12, quindi il ribaltamento è univoco e non si ripete.

UPDATE `tipi_documento`
SET `scadenza_prefissata` = CONCAT(
    SUBSTRING(`scadenza_prefissata`, 4, 2),
    '-',
    SUBSTRING(`scadenza_prefissata`, 1, 2)
)
WHERE `scadenza_prefissata` REGEXP '^(0[1-9]|1[0-2])-(1[3-9]|2[0-9]|3[01])$';

-- Date che prima erano nel PHP di form_documenti e form_documenti_wizard.
-- Solo per codice: anga_ricevuta_* e rentri_ricevuta* = 30 aprile, albo_ricevuta* = 31 gennaio.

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

SELECT `id`, `codice`, `nome`, `scadenza_prefissata`
FROM `tipi_documento`
WHERE `scadenza_prefissata` IS NOT NULL
ORDER BY `id`;
