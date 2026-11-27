-- ============================================================
-- Pigliacelli — N1: firme di default sul template contratto
-- DB: pigliacelli
--
-- Copia usata sull'invio: contratti.sign_boxes_json (gia' presente).
--
-- CHECK prima:
--   SHOW COLUMNS FROM contratti_template LIKE 'sign_boxes_json';
-- Se la colonna c'e' gia', non rieseguire l'ALTER.
-- ============================================================

ALTER TABLE `contratti_template`
  ADD COLUMN `sign_boxes_json` LONGTEXT NULL
    COMMENT 'Firme di default (schema EGN_SIGN / mm). Copiate su contratti.sign_boxes_json';
