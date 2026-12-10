-- Allegato L (medico competente). Database: pigliacelli. Idempotente.
-- Il ruolo in stampa è fisso: rappresentante legale.

ALTER TABLE subvettori_dichiarazioni
    ADD COLUMN IF NOT EXISTS medico_competente VARCHAR(255) NULL DEFAULT NULL;
