-- Mittente PEC del solo invio contratto al subvettore (blank send_magic_link).
-- Database: pigliacelli (MySQL / MariaDB). Idempotente.
-- Valore = nome del profilo in Scriptcase, Tools > API.
-- Stringa vuota: quella mail torna sullo SMTP custom (smtp_api).
-- Le altre mail del portale non leggono questa chiave.

INSERT INTO sec_settings (set_name, set_value) VALUES
    ('smtp_api_pec', 'smtp_api_pec')
ON DUPLICATE KEY UPDATE set_name = set_name;
