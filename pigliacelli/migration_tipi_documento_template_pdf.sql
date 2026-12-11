-- tipi_documento: PDF master dello step 6 e riquadri firma sul tipo.
-- template_pdf: path del file (come documenti.file). NULL finche' non si carica.
-- sign_boxes_json: stesso schema di documenti.sign_boxes_json. NULL su tutti i tipi.
--   Si riempie solo su informativa_privacy e codice_etico_231 (blank sul tipo).
--   manuale_vettore resta NULL: sola visione, niente riquadri.
-- Pensata per grid_template_doc_wizard. Gli altri tipi restano NULL.
-- Nessun UPDATE in questa migration.
--
-- Se una colonna esiste gia', non rieseguire il suo ALTER.

ALTER TABLE `tipi_documento`
  ADD COLUMN `template_pdf` VARCHAR(255) NULL DEFAULT NULL
    COMMENT 'PDF master wizard step 6. NULL se il tipo non ha un file caricato'
    AFTER `codice`;

ALTER TABLE `tipi_documento`
  ADD COLUMN `sign_boxes_json` LONGTEXT NULL
    COMMENT 'Riquadri firma del PDF master (schema EGN_SIGN / mm). NULL se il tipo non si firma'
    AFTER `template_pdf`;
