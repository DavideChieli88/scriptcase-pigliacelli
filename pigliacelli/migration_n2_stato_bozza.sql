-- ============================================================
-- N2 — stato documento 9 = Bozza
--
-- Dopo migration_n2_stato_firma_rifiutata.sql (id 8).
-- Firma con PDF ma senza riquadri (sign_boxes_json senza 'page').
-- Con i riquadri lo stato torna 5 (Da firmare). 6, 7 e 8 non si toccano.
--
-- Prima:
--   SELECT id, nome FROM stato_documenti ORDER BY id;
-- ============================================================

INSERT INTO `stato_documenti` (`id`, `nome`) VALUES
  (9, 'Bozza')
ON DUPLICATE KEY UPDATE `nome` = VALUES(`nome`);

UPDATE `documenti`
SET `stato_documento_id` = 9
WHERE LOWER(TRIM(COALESCE(`modalita`, ''))) = 'firma'
  AND COALESCE(`stato_documento_id`, 0) = 5
  AND INSTR(COALESCE(`sign_boxes_json`, ''), 'page') = 0;

ALTER TABLE `stato_documenti` AUTO_INCREMENT = 10;
