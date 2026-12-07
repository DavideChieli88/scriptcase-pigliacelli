-- Firmatario committente.
-- Database: pigliacelli (MySQL / MariaDB). Idempotente.
-- La scelta flussi è un campo di sec_users (utenti gruppo 5).
-- Email e telefono restano in sec_settings. Il nome resta committente_legale_nome_completo.

ALTER TABLE sec_users
    ADD COLUMN IF NOT EXISTS committente_firma_ambito ENUM('tutti', 'quadro', 'appendici') NOT NULL DEFAULT 'tutti';

ALTER TABLE sec_users
    MODIFY committente_firma_ambito ENUM('tutti', 'quadro', 'appendici') NOT NULL DEFAULT 'tutti';

DELETE FROM sec_settings WHERE set_name = 'committente_firma_ambito';

INSERT INTO sec_settings (set_name, set_value) VALUES
    ('committente_legale_email_appendici', ''),
    ('committente_legale_phone_appendici', '')
ON DUPLICATE KEY UPDATE set_name = set_name;

-- Sul form utenti (sec_users), per il gruppo 5, select:
--   tutti      = Tutti. Tipo 1 sulla coppia quadro, tipo 2 e 3 sulla coppia appendici.
--   quadro     = Contratto quadro. Solo tipo 1.
--   appendici  = Appendici. Solo tipo 2 e 3.
-- Gli utenti già presenti restano su tutti.
