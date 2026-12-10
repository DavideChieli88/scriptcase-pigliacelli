/*
    Sgam TEST 32 — 5 viaggi per subvettore 99011 → contratto tipo 3
    (appendice variazione tariffa). Dopo il tipo 2 dello script 31.

    Il job apre il tipo 3 solo se carico e scarico esistono gia e cambia
    la tariffa (importo, extra o totale). Localita nuove = tipo 2.
    Qui le localita restano quelle del tipo 2, cambiano solo gli importi.

    Prerequisiti:
      1. sgam_test_29 + 30 + 31 gia eseguiti
      2. su Pigliacelli il job ha gia importato le 5 tratte del tipo 2
         (991201 FIRENZE→BOLOGNA, 991202 ANCONA→PADOVA, 991203 TARANTO→BERGAMO,
          991204 CAGLIARI→LIVORNO, 991205 TRIESTE→PARMA)
         e wizard_complete = 1

    Chiavi (stesse localita del tipo 2, tariffe diverse):
      VETTORE 99011
      991301 | FIRENZE  → BOLOGNA | tariffa 190 | extra 18 | nolo 250   (era 168 / 14 / 230)
      991302 | ANCONA   → PADOVA  | tariffa 240 | extra 26 | nolo 300   (era 210 / 22 / 275)
      991303 | TARANTO  → BERGAMO | tariffa 175 | extra 16 | nolo 240   (era 155 / 11 / 215)
      991304 | CAGLIARI → LIVORNO | tariffa 205 | extra 20 | nolo 265   (era 188 / 16 / 245)
      991305 | TRIESTE  → PARMA   | tariffa 198 | extra 15 | nolo 250   (era 172 / 12 / 225)

    Clona il viaggio tipo 2 corrispondente e cambia numero e importi.
    Non tocca i viaggi gia presenti e non cambia le localita.

    Date viaggio e INSERT/UPDATE_DATA_ORA = GETDATE() all'esecuzione.

    Flusso su Pigliacelli:
      1. questo script su Sgam (DBeaver: Esegui script)
      2. check_new_trips_nuovo_contratto_basevettori_v2
         -> le 5 tratte gia note vengono aggiornate
         -> UN contratto tipo 3 con quelle 5 tratte

    Un solo batch, senza punto e virgola: DBeaver "Esegui script".
*/

SET NOCOUNT ON
SET XACT_ABORT ON
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

DECLARE @Societa smallint = 1
DECLARE @Anno smallint = 2026
DECLARE @Codice int = 99011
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
        RAISERROR('Il subvettore 99011 non e attivo. Esegui prima sgam_test_29_nuovo_subvettore_99011.sql.', 16, 1)
        RETURN
    END

SELECT
    @Filiale = FILIALE
FROM dbo.T2ViaggiVettori
WHERE SOCIETA = @Societa
  AND ANNO = @Anno
  AND NUMERO = 991201
  AND VETTORE = @Codice
  AND TARIFFA = 'G'
  AND IMPORTO_UNITARIO > 0

IF @Filiale IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Manca il viaggio 2026 991201 del vettore 99011. Esegui prima sgam_test_31 e il job.', 16, 1)
        RETURN
    END

IF NOT EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiVettori
    WHERE SOCIETA = @Societa
      AND ANNO = @Anno
      AND VETTORE = @Codice
      AND NUMERO IN (991201, 991202, 991203, 991204, 991205)
    HAVING COUNT(*) = 5
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Servono i cinque viaggi tipo 2: 991201, 991202, 991203, 991204, 991205.', 16, 1)
        RETURN
    END

SELECT TOP (1)
    @FilialeCliente = CLIENTE_FILIALE,
    @NumeroCarico = CLIENTE_NUMERO_CARICO_SCARICO
FROM dbo.T2ViaggiVettoriClienti
WHERE SOCIETA = @Societa
  AND ANNO = @Anno
  AND FILIALE = @Filiale
  AND NUMERO = 991201
  AND OPERAZIONE = 'C'
  AND CLIENTE_NUMERO IS NOT NULL
  AND CLIENTE_NUMERO <> 0
ORDER BY PROGRESSIVO

IF @NumeroCarico IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Il viaggio 991201 non ha il carico collegato al viaggio cliente.', 16, 1)
        RETURN
    END

IF OBJECT_ID('tempdb..#viaggi32') IS NOT NULL DROP TABLE #viaggi32
CREATE TABLE #viaggi32 (
    ordine int NOT NULL,
    numero int NOT NULL,
    origine int NOT NULL,
    tariffa money NOT NULL,
    extra money NOT NULL,
    nolo money NOT NULL,
    label nvarchar(80) NOT NULL
)

INSERT INTO #viaggi32 (ordine, numero, origine, tariffa, extra, nolo, label) VALUES
(1, 991301, 991201, 190, 18, 250, N'FIRENZE-BOLOGNA'),
(2, 991302, 991202, 240, 26, 300, N'ANCONA-PADOVA'),
(3, 991303, 991203, 175, 16, 240, N'TARANTO-BERGAMO'),
(4, 991304, 991204, 205, 20, 265, N'CAGLIARI-LIVORNO'),
(5, 991305, 991205, 198, 15, 250, N'TRIESTE-PARMA')

IF EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiVettori v
    INNER JOIN #viaggi32 t ON t.numero = v.NUMERO
    WHERE v.SOCIETA = @Societa
      AND v.ANNO = @Anno
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Uno dei numeri 991301-991305 esiste gia in T2ViaggiVettori 2026.', 16, 1)
        RETURN
    END

IF EXISTS (
    SELECT 1
    FROM dbo.T2ViaggiClienti c
    INNER JOIN #viaggi32 t ON t.numero = c.NUMERO
    WHERE c.SOCIETA = @Societa
      AND c.ANNO = @Anno
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Uno dei numeri 991301-991305 esiste gia in T2ViaggiClienti 2026.', 16, 1)
        RETURN
    END

BEGIN TRY
    BEGIN TRANSACTION

    DECLARE cur32 CURSOR LOCAL FAST_FORWARD FOR
        SELECT numero, origine, tariffa, extra, nolo, label
        FROM #viaggi32
        ORDER BY ordine

    OPEN cur32
    FETCH NEXT FROM cur32 INTO @NumeroNuovo, @NumeroOrigine, @Tariffa, @Extra, @NoloCliente, @Label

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
            DESCRIZIONE = N'VIAGGIO TEST PIGLIACELLI 99011 TIPO3 ' + @Label,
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
        SET MERCE_DESCRIZIONE = N'MERCE TEST PIGLIACELLI 99011 TIPO3 ' + @Label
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
            DESCRIZIONE_TARIFFA = 'TEST PIGLIACELLI 99011 TIPO3 ' + CAST(@Label AS varchar(80)),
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

        FETCH NEXT FROM cur32 INTO @NumeroNuovo, @NumeroOrigine, @Tariffa, @Extra, @NoloCliente, @Label
    END

    CLOSE cur32
    DEALLOCATE cur32

    COMMIT TRANSACTION
END TRY
BEGIN CATCH
    IF CURSOR_STATUS('local', 'cur32') >= -1
    BEGIN
        CLOSE cur32
        DEALLOCATE cur32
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
  AND v.NUMERO IN (991301, 991302, 991303, 991304, 991305)
ORDER BY v.NUMERO

SELECT c.NUMERO, c.OPERAZIONE, RTRIM(c.LOCALITA) AS LOCALITA, c.CLIENTE_NUMERO
FROM dbo.T2ViaggiVettoriClienti c
WHERE c.SOCIETA = @Societa
  AND c.ANNO = @Anno
  AND c.FILIALE = @Filiale
  AND c.NUMERO IN (991301, 991302, 991303, 991304, 991305)
  AND c.OPERAZIONE IN ('C', 'S')
ORDER BY c.NUMERO, c.OPERAZIONE, c.PROGRESSIVO

SELECT vcl.NUMERO, vcl.IMPORTO_TOTALE AS tariffa_cliente
FROM dbo.T2ViaggiClienti vcl
WHERE vcl.SOCIETA = @Societa
  AND vcl.ANNO = @Anno
  AND vcl.FILIALE = @FilialeCliente
  AND vcl.NUMERO IN (991301, 991302, 991303, 991304, 991305)
ORDER BY vcl.NUMERO
