/*
    Sgam TEST 28 — 3 viaggi per subvettore 99010 → contratto tipo 3
    (appendice variazione tariffa). Dopo il tipo 2 dello script 27.

    Il job apre il tipo 3 solo se carico e scarico esistono gia e cambia
    la tariffa (importo, extra o totale). Localita nuove = tipo 2.
    Qui le localita restano quelle del tipo 2, cambiano solo gli importi.

    Prerequisiti:
      1. sgam_test_25 + 26 + 27 gia eseguiti
      2. su Pigliacelli il job ha gia importato le 3 tratte del tipo 2
         (990149 FIRENZE→BOLOGNA, 990159 ANCONA→PADOVA, 990169 TARANTO→BERGAMO)
         e wizard_complete = 1

    Chiavi (stesse localita del tipo 2, tariffe diverse):
      VETTORE 99010
      990179 | FIRENZE → BOLOGNA | tariffa 190 | extra 18 | nolo 250   (era 168 / 14 / 230)
      990189 | ANCONA  → PADOVA  | tariffa 240 | extra 26 | nolo 300   (era 210 / 22 / 275)
      990199 | TARANTO → BERGAMO | tariffa 175 | extra 16 | nolo 240   (era 155 / 11 / 215)

    Clona il viaggio tipo 2 corrispondente e cambia numero e importi.
    Non tocca i viaggi gia presenti e non cambia le localita.

    Date viaggio e INSERT/UPDATE_DATA_ORA = GETDATE() all'esecuzione.

    Flusso su Pigliacelli:
      1. questo script su Sgam (DBeaver: Esegui script)
      2. check_new_trips_nuovo_contratto_basevettori_v2
         -> le 3 tratte gia note vengono aggiornate
         -> UN contratto tipo 3 con quelle 3 tratte

    Template: il pre-invio (form_contratto_html_preinvio) per tipo 2 e tipo 3
    cerca lo stesso default, contratti_template con tipo_contratto_id IN (2, 3)
    e is_default = 1. Appendice standard e tipo 2: se e l'unico default,
    il tipo 3 la propone. Verifica dopo il job, aprendo il pre-invio del
    contratto tipo 3, oppure:

      SELECT c.id, c.tipo_contratto_id, c.template_id,
             t.nome, t.tipo_contratto_id AS tpl_tipo, t.is_default
      FROM contratti c
      LEFT JOIN contratti_template t ON t.id = c.template_id
      INNER JOIN subvettori_contratti sc ON sc.contratto_id = c.id
      INNER JOIN subvettori s ON s.id = sc.subvettore_id
      WHERE s.codice_sga = '99010'
        AND c.tipo_contratto_id = 3
      ORDER BY c.id DESC;

    template_id resta vuoto finche non si apre il pre-invio: li il default
    viene scritto sul form.

    Un solo batch, senza punto e virgola: DBeaver "Esegui script".
*/

SET NOCOUNT ON
SET XACT_ABORT ON
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

DECLARE @Societa smallint = 1
DECLARE @Anno smallint = 2026
DECLARE @Codice int = 99010
DECLARE @SyncNow datetime = GETDATE()

DECLARE @Filiale varchar(2)
DECLARE @FilialeCliente varchar(2)
DECLARE @NumeroClienteOrigine int
DECLARE @NumeroCarico smallint
DECLARE @NumeroOrigine int
DECLARE @cols nvarchar(max)
DECLARE @sql nvarchar(max)
DECLARE @ErrMsg nvarchar(2048)

DECLARE @NumeroNuovo int
DECLARE @Tariffa money
DECLARE @Extra money
DECLARE @NoloCliente money
DECLARE @Label nvarchar(80)

IF NOT EXISTS (
    SELECT 1
    FROM dbo.T2BaseVettori
    WHERE SOCIETA = @Societa
      AND CODICE = @Codice
      AND ATTIVO = 'S'
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Il subvettore 99010 non e attivo. Esegui prima sgam_test_25_nuovo_subvettore_99010.sql.', 16, 1)
        RETURN
    END

SELECT
    @Filiale = FILIALE
FROM dbo.T2ViaggiVettori
WHERE SOCIETA = @Societa
  AND ANNO = @Anno
  AND NUMERO = 990149
  AND VETTORE = @Codice
  AND TARIFFA = 'G'
  AND IMPORTO_UNITARIO > 0

IF @Filiale IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Manca il viaggio 2026 990149 del vettore 99010. Esegui prima sgam_test_27 e il job.', 16, 1)
        RETURN
    END

IF NOT EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiVettori
    WHERE SOCIETA = @Societa
      AND ANNO = @Anno
      AND VETTORE = @Codice
      AND NUMERO IN (990149, 990159, 990169)
    HAVING COUNT(*) = 3
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Servono i tre viaggi tipo 2: 990149, 990159, 990169.', 16, 1)
        RETURN
    END

SELECT TOP (1)
    @FilialeCliente = CLIENTE_FILIALE,
    @NumeroCarico = CLIENTE_NUMERO_CARICO_SCARICO
FROM dbo.T2ViaggiVettoriClienti
WHERE SOCIETA = @Societa
  AND ANNO = @Anno
  AND FILIALE = @Filiale
  AND NUMERO = 990149
  AND OPERAZIONE = 'C'
  AND CLIENTE_NUMERO IS NOT NULL
  AND CLIENTE_NUMERO <> 0
ORDER BY PROGRESSIVO

IF @NumeroCarico IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Il viaggio 990149 non ha il carico collegato al viaggio cliente.', 16, 1)
        RETURN
    END

IF OBJECT_ID('tempdb..#viaggi28') IS NOT NULL DROP TABLE #viaggi28
CREATE TABLE #viaggi28 (
    ordine int NOT NULL,
    numero int NOT NULL,
    origine int NOT NULL,
    tariffa money NOT NULL,
    extra money NOT NULL,
    nolo money NOT NULL,
    label nvarchar(80) NOT NULL
)

INSERT INTO #viaggi28 (ordine, numero, origine, tariffa, extra, nolo, label) VALUES
(1, 990179, 990149, 190, 18, 250, N'FIRENZE-BOLOGNA'),
(2, 990189, 990159, 240, 26, 300, N'ANCONA-PADOVA'),
(3, 990199, 990169, 175, 16, 240, N'TARANTO-BERGAMO')

IF EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiVettori v
    INNER JOIN #viaggi28 t ON t.numero = v.NUMERO
    WHERE v.SOCIETA = @Societa
      AND v.ANNO = @Anno
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Uno dei numeri 990179/990189/990199 esiste gia in T2ViaggiVettori 2026.', 16, 1)
        RETURN
    END

IF EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiClienti c
    INNER JOIN #viaggi28 t ON t.numero = c.NUMERO
    WHERE c.SOCIETA = @Societa
      AND c.ANNO = @Anno
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Uno dei numeri 990179/990189/990199 esiste gia in T2ViaggiClienti 2026.', 16, 1)
        RETURN
    END

BEGIN TRY
    BEGIN TRANSACTION

    DECLARE cur28 CURSOR LOCAL FAST_FORWARD FOR
        SELECT numero, origine, tariffa, extra, nolo, label
        FROM #viaggi28
        ORDER BY ordine

    OPEN cur28
    FETCH NEXT FROM cur28 INTO @NumeroNuovo, @NumeroOrigine, @Tariffa, @Extra, @NoloCliente, @Label

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @NumeroClienteOrigine = @NumeroOrigine

        /* Viaggio cliente: stesse localita, nolo nuovo */
        IF OBJECT_ID('tempdb..#srcCli') IS NOT NULL DROP TABLE #srcCli
        SELECT *
        INTO #srcCli
        FROM dbo.T2ViaggiClienti
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @FilialeCliente
          AND NUMERO = @NumeroClienteOrigine

        UPDATE #srcCli
        SET NUMERO = @NumeroNuovo,
            DESCRIZIONE = N'VIAGGIO TEST PIGLIACELLI 99010 TIPO3 ' + @Label,
            ORDINE_RIFERIMENTO = N'TEST-T3-' + CAST(@NumeroNuovo AS varchar(12)),
            IMPORTO_UNITARIO = @NoloCliente,
            IMPORTO_LORDO = @NoloCliente,
            IMPORTO_TOTALE = @NoloCliente,
            CONTROVALORE_IMPORTO_LORDO = @NoloCliente,
            CONTROVALORE_IMPORTO_TOTALE = @NoloCliente,
            MAGGIORAZIONE = 0,
            INSERT_DATA_ORA = @SyncNow,
            UPDATE_DATA_ORA = @SyncNow

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiClienti')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiClienti (' + @cols + N') SELECT ' + @cols + N' FROM #srcCli'
        EXEC sys.sp_executesql @sql

        /* Carichi/scarichi cliente: localita invariate */
        IF OBJECT_ID('tempdb..#srcCs') IS NOT NULL DROP TABLE #srcCs
        SELECT *
        INTO #srcCs
        FROM dbo.T2ViaggiClientiCarichiScarichi
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @FilialeCliente
          AND NUMERO = @NumeroClienteOrigine

        UPDATE #srcCs
        SET NUMERO = @NumeroNuovo

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiClientiCarichiScarichi')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiClientiCarichiScarichi (' + @cols + N') SELECT ' + @cols + N' FROM #srcCs'
        EXEC sys.sp_executesql @sql

        /* Merci */
        IF OBJECT_ID('tempdb..#srcMerci') IS NOT NULL DROP TABLE #srcMerci
        SELECT *
        INTO #srcMerci
        FROM dbo.T2ViaggiClientiCarichiScarichiMerci
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @FilialeCliente
          AND NUMERO = @NumeroClienteOrigine

        UPDATE #srcMerci
        SET NUMERO = @NumeroNuovo

        UPDATE #srcMerci
        SET MERCE_DESCRIZIONE = N'MERCE TEST PIGLIACELLI 99010 TIPO3 ' + @Label
        WHERE NUMERO_CARICO_SCARICO = @NumeroCarico

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiClientiCarichiScarichiMerci')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiClientiCarichiScarichiMerci (' + @cols + N') SELECT ' + @cols + N' FROM #srcMerci'
        EXEC sys.sp_executesql @sql

        /* Viaggio vettore: stessa tratta, tariffa nuova */
        IF OBJECT_ID('tempdb..#srcVet') IS NOT NULL DROP TABLE #srcVet
        SELECT *
        INTO #srcVet
        FROM dbo.T2ViaggiVettori
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @Filiale
          AND NUMERO = @NumeroOrigine

        UPDATE #srcVet
        SET NUMERO = @NumeroNuovo,
            DESCRIZIONE_TARIFFA = 'TEST PIGLIACELLI 99010 TIPO3 ' + CAST(@Label AS varchar(80)),
            IMPORTO_UNITARIO = @Tariffa,
            IMPORTO_TOTALE = @Tariffa,
            CONTROVALORE_IMPORTO_TOTALE = @Tariffa,
            PARTENZA_DATA_ORA = CONVERT(varchar(8), GETDATE(), 112) + ' ' + CONVERT(varchar(8), GETDATE(), 108),
            DATA = CONVERT(varchar(8), GETDATE(), 112),
            DATA_COMPETENZA = CONVERT(varchar(8), GETDATE(), 112),
            INSERT_DATA_ORA = @SyncNow,
            UPDATE_DATA_ORA = @SyncNow

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiVettori')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiVettori (' + @cols + N') SELECT ' + @cols + N' FROM #srcVet'
        EXEC sys.sp_executesql @sql

        /* Ponte C/S: localita invariate, puntano al nuovo viaggio cliente */
        IF OBJECT_ID('tempdb..#srcOp') IS NOT NULL DROP TABLE #srcOp
        SELECT *
        INTO #srcOp
        FROM dbo.T2ViaggiVettoriClienti
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @Filiale
          AND NUMERO = @NumeroOrigine

        UPDATE #srcOp
        SET NUMERO = @NumeroNuovo,
            CLIENTE_ANNO = @Anno,
            CLIENTE_FILIALE = @FilialeCliente,
            CLIENTE_NUMERO = @NumeroNuovo

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiVettoriClienti')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiVettoriClienti (' + @cols + N') SELECT ' + @cols + N' FROM #srcOp'
        EXEC sys.sp_executesql @sql

        /* Extra nuovo */
        IF OBJECT_ID('tempdb..#srcAddebiti') IS NOT NULL DROP TABLE #srcAddebiti
        SELECT *
        INTO #srcAddebiti
        FROM dbo.T2ViaggiVettoriAddebiti
        WHERE SOCIETA = @Societa
          AND ANNO = @Anno
          AND FILIALE = @Filiale
          AND NUMERO = @NumeroOrigine

        UPDATE #srcAddebiti
        SET NUMERO = @NumeroNuovo,
            IMPORTO_TOTALE = @Extra

        SELECT @cols = STUFF((
            SELECT ',' + QUOTENAME(c.name)
            FROM sys.columns c
            WHERE c.object_id = OBJECT_ID(N'dbo.T2ViaggiVettoriAddebiti')
              AND c.is_identity = 0
              AND c.is_computed = 0
              AND c.system_type_id <> 189
            ORDER BY c.column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'nvarchar(max)'), 1, 1, N'')

        SET @sql = N'INSERT INTO dbo.T2ViaggiVettoriAddebiti (' + @cols + N') SELECT ' + @cols + N' FROM #srcAddebiti'
        EXEC sys.sp_executesql @sql

        FETCH NEXT FROM cur28 INTO @NumeroNuovo, @NumeroOrigine, @Tariffa, @Extra, @NoloCliente, @Label
    END

    CLOSE cur28
    DEALLOCATE cur28

    COMMIT TRANSACTION
END TRY
BEGIN CATCH
    IF CURSOR_STATUS('local', 'cur28') >= -1
    BEGIN
        CLOSE cur28
        DEALLOCATE cur28
    END
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION
    SET @ErrMsg = LEFT(ERROR_MESSAGE(), 2048)
    RAISERROR(@ErrMsg, 16, 1)
    RETURN
END CATCH

SELECT
    v.ANNO,
    v.FILIALE,
    v.NUMERO,
    v.VETTORE,
    v.TARIFFA,
    v.IMPORTO_UNITARIO AS tariffa_subvettore,
    (
        SELECT COALESCE(SUM(a.IMPORTO_TOTALE), 0)
        FROM dbo.T2ViaggiVettoriAddebiti a
        WHERE a.SOCIETA = v.SOCIETA AND a.ANNO = v.ANNO AND a.NUMERO = v.NUMERO
    ) AS extra,
    (
        SELECT TOP 1 RTRIM(c.LOCALITA)
        FROM dbo.T2ViaggiVettoriClienti c
        WHERE c.SOCIETA = v.SOCIETA AND c.ANNO = v.ANNO AND c.NUMERO = v.NUMERO AND c.OPERAZIONE = 'C'
        ORDER BY c.PROGRESSIVO
    ) AS carico,
    (
        SELECT TOP 1 RTRIM(c.LOCALITA)
        FROM dbo.T2ViaggiVettoriClienti c
        WHERE c.SOCIETA = v.SOCIETA AND c.ANNO = v.ANNO AND c.NUMERO = v.NUMERO AND c.OPERAZIONE = 'S'
        ORDER BY c.PROGRESSIVO
    ) AS scarico,
    v.UPDATE_DATA_ORA
FROM dbo.T2ViaggiVettori v
WHERE v.SOCIETA = @Societa
  AND v.ANNO = @Anno
  AND v.VETTORE = @Codice
  AND v.NUMERO IN (990179, 990189, 990199)
ORDER BY v.NUMERO

SELECT c.NUMERO, c.OPERAZIONE, RTRIM(c.LOCALITA) AS LOCALITA, c.CLIENTE_NUMERO
FROM dbo.T2ViaggiVettoriClienti c
WHERE c.SOCIETA = @Societa
  AND c.ANNO = @Anno
  AND c.FILIALE = @Filiale
  AND c.NUMERO IN (990179, 990189, 990199)
  AND c.OPERAZIONE IN ('C', 'S')
ORDER BY c.NUMERO, c.OPERAZIONE, c.PROGRESSIVO

SELECT vcl.NUMERO, vcl.IMPORTO_TOTALE AS tariffa_cliente
FROM dbo.T2ViaggiClienti vcl
WHERE vcl.SOCIETA = @Societa
  AND vcl.ANNO = @Anno
  AND vcl.FILIALE = @FilialeCliente
  AND vcl.NUMERO IN (990179, 990189, 990199)
ORDER BY vcl.NUMERO
