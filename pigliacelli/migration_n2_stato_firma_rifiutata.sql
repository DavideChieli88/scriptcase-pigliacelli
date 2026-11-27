-- ============================================================
-- N2 — stato documento 8 = Firma rifiutata
--
-- Dopo migration_n2_stati_documento.sql (id 4–7).
-- Non riusa lo stato 3 (Da revisionare): quello è la correzione
-- di un upload, non il rifiuto della firma EasyGN.
--
-- Prima:
--   SELECT id, nome FROM stato_documenti ORDER BY id;
-- ============================================================

INSERT INTO `stato_documenti` (`id`, `nome`) VALUES
  (8, 'Firma rifiutata')
ON DUPLICATE KEY UPDATE `nome` = VALUES(`nome`);

ALTER TABLE `stato_documenti` AUTO_INCREMENT = 9;
