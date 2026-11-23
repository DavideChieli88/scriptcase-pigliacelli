-- ============================================================
-- N2 — nuovi stati in `stato_documenti` (id > 3)
--
-- Esistenti:
--   1 = In attesa di caricamento
--   2 = Caricato
--   3 = Da revisionare
--
-- Nuovi:
--   4 = Da visionare
--   5 = Da firmare
--   6 = Visionato
--   7 = Firmato
--
-- Prima:
--   SELECT id, nome FROM stato_documenti ORDER BY id;
-- ============================================================

INSERT INTO `stato_documenti` (`id`, `nome`) VALUES
  (4, 'Da visionare'),
  (5, 'Da firmare'),
  (6, 'Visionato'),
  (7, 'Firmato')
ON DUPLICATE KEY UPDATE `nome` = VALUES(`nome`);

-- Allinea AUTO_INCREMENT oltre 7 (opzionale)
ALTER TABLE `stato_documenti` AUTO_INCREMENT = 8;

-- ------------------------------------------------------------
-- Backfill solo istanze N2 (modalita visione|firma)
-- ------------------------------------------------------------

UPDATE documenti
SET stato_documento_id = 4,
    updated_at = NOW()
WHERE LOWER(TRIM(COALESCE(modalita, ''))) = 'visione'
  AND file IS NOT NULL AND TRIM(file) <> ''
  AND (presa_visione_at IS NULL OR presa_visione_at = '0000-00-00 00:00:00')
  AND COALESCE(stato_documento_id, 0) IN (0, 1, 2);

UPDATE documenti
SET stato_documento_id = 6,
    updated_at = NOW()
WHERE LOWER(TRIM(COALESCE(modalita, ''))) = 'visione'
  AND presa_visione_at IS NOT NULL
  AND presa_visione_at <> '0000-00-00 00:00:00'
  AND COALESCE(stato_documento_id, 0) <> 6;

UPDATE documenti
SET stato_documento_id = 5,
    updated_at = NOW()
WHERE LOWER(TRIM(COALESCE(modalita, ''))) = 'firma'
  AND file IS NOT NULL AND TRIM(file) <> ''
  AND (firmato_il IS NULL OR firmato_il = '0000-00-00 00:00:00')
  AND COALESCE(stato_documento_id, 0) IN (0, 1, 2);

UPDATE documenti
SET stato_documento_id = 7,
    updated_at = NOW()
WHERE LOWER(TRIM(COALESCE(modalita, ''))) = 'firma'
  AND firmato_il IS NOT NULL
  AND firmato_il <> '0000-00-00 00:00:00'
  AND COALESCE(stato_documento_id, 0) <> 7;

UPDATE documenti
SET stato_documento_id = 1,
    updated_at = NOW()
WHERE LOWER(TRIM(COALESCE(modalita, ''))) IN ('visione', 'firma')
  AND (file IS NULL OR TRIM(file) = '')
  AND COALESCE(stato_documento_id, 0) NOT IN (1, 3);

-- Verifica
-- SELECT id, nome FROM stato_documenti ORDER BY id;
-- SELECT stato_documento_id, modalita, COUNT(*) FROM documenti GROUP BY 1, 2;
