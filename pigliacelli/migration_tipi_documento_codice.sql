-- tipi_documento.codice: chiave stabile per ogni tipo, indipendente dal nome.
-- Minuscolo, underscore, univoco. Gli id sono quelli del DB attuale.
-- Non esporre il campo in form, oppure metterlo in sola lettura.
--
-- Se la colonna esiste già, non rieseguire l'ALTER.
-- Gli UPDATE sono ripetibili: toccano solo le righe con codice ancora NULL.
-- Un tipo inserito dopo questa migration resta NULL finché non gli si assegna un codice.

ALTER TABLE `tipi_documento`
  ADD COLUMN `codice` VARCHAR(64) NULL
    COMMENT 'Chiave stabile, univoca. Minuscolo con underscore.'
    AFTER `nome`,
  ADD UNIQUE KEY `uq_tipi_documento_codice` (`codice`);

UPDATE `tipi_documento` SET `codice` = 'copia_documento_legale_rappresentante' WHERE `id` = 1  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'certificato_ren'                      WHERE `id` = 2  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'durc'                                 WHERE `id` = 3  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'certificato_albo'                     WHERE `id` = 4  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'albo_ricevuta'                        WHERE `id` = 5  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'visura_camerale'                      WHERE `id` = 6  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'elenco_automezzi'                     WHERE `id` = 7  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'polizza_vettoriale'                   WHERE `id` = 8  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'white_list'                           WHERE `id` = 9  AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'dichiarazione'                        WHERE `id` = 10 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_auth_cat1'                       WHERE `id` = 11 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_ricevuta_cat1'                   WHERE `id` = 12 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'rentri_iscrizione'                    WHERE `id` = 13 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'rentri_ricevuta'                      WHERE `id` = 14 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'polizza_rct_rco'                      WHERE `id` = 15 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'polizza_rca'                          WHERE `id` = 16 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'elenco_autisti'                       WHERE `id` = 17 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'idoneita_sanitaria'                   WHERE `id` = 18 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'patenti_autisti'                      WHERE `id` = 19 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'formazione_sicurezza'                 WHERE `id` = 20 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'formazione_dpi'                       WHERE `id` = 21 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'carta_circolazione'                   WHERE `id` = 22 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'permesso_soggiorno'                   WHERE `id` = 30 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'informativa_privacy'                  WHERE `id` = 31 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'manuale_vettore'                      WHERE `id` = 32 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'codice_etico_231'                     WHERE `id` = 33 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_auth_cat4'                       WHERE `id` = 34 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_ricevuta_cat4'                   WHERE `id` = 35 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_auth_cat5'                       WHERE `id` = 36 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'anga_ricevuta_cat5'                   WHERE `id` = 37 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'cqc_autisti'                          WHERE `id` = 38 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'durf'                                 WHERE `id` = 39 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'iso_9001'                             WHERE `id` = 40 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'iso_14001'                            WHERE `id` = 41 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'iso_45001'                            WHERE `id` = 42 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'sqas'                                 WHERE `id` = 43 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'diagnosi_energetica'                  WHERE `id` = 44 AND `codice` IS NULL;
UPDATE `tipi_documento` SET `codice` = 'enea_diagnosi'                        WHERE `id` = 45 AND `codice` IS NULL;
