/*
    Sgam TEST — secondo subvettore con una E_MAIL gia presente.

    Eseguire a mano su Sgam. Inserisce solo il codice 99008.
    Non modifica il vettore che ha gia questa email.

    E_MAIL = dantebalestra07@gmail.com (deve esistere gia su un vettore attivo).
    PEC = endlessnightmare@hotmail.it (stessa del test 99007, indirizzo valido:
    il triangolo non dipende dalla PEC).

    Poi lanciare upsert_subvectors_basevettori su Pigliacelli.
    Atteso nel log: UTENZA skip email=dantebalestra07@gmail.com gia login di altro subvettore
    Atteso in MySQL, se quel login ha gia sec_users:
      - subvettori 99008.login_subvettore = la stessa email
      - nessuna riga sec_users con quel login e subvettore_id di 99008
      - l'utente del vettore originale resta attivo
      - il triangolo change_subvector_email compare sui contratti di 99008
*/


SET NOCOUNT ON
SET XACT_ABORT ON
SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON

DECLARE @Societa smallint = 1
DECLARE @NuovoCodice int = 99008
DECLARE @CodiceOrigine int
DECLARE @Ragione nvarchar(100) = N'TEST PIGLIACELLI VETTORE 99008 EMAIL DUPLICATA'
DECLARE @Piva varchar(11) = '99008000001'
DECLARE @CodiceFiscale varchar(20) = 'TSTVTR9900800001'
DECLARE @Email varchar(100) = 'dantebalestra07@gmail.com'
DECLARE @Pec varchar(100) = 'endlessnightmare@hotmail.it'
DECLARE @TplCodice int
DECLARE @TplFornitore int
DECLARE @cols nvarchar(max)
DECLARE @sql nvarchar(max)
DECLARE @ErrMsg nvarchar(2048)

SELECT TOP (1)
    @CodiceOrigine = CODICE
FROM dbo.T2BaseVettori
WHERE SOCIETA = @Societa
  AND ATTIVO = 'S'
  AND CODICE <> @NuovoCodice
  AND RTRIM(E_MAIL) = @Email
ORDER BY CODICE

IF @CodiceOrigine IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Nessun T2BaseVettori attivo ha gia E_MAIL dantebalestra07@gmail.com. Senza quel vettore il duplicato non si riproduce.', 16, 1)
        RETURN
    END

IF EXISTS (
    SELECT 1
    FROM dbo.T2BaseVettori
    WHERE SOCIETA = @Societa
      AND CODICE = @NuovoCodice
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('T2BaseVettori ha gia il codice 99008. Cambia @NuovoCodice in cima allo script.', 16, 1)
        RETURN
    END

IF EXISTS (
    SELECT 1
    FROM dbo.BaCliFor
    WHERE SOCIETA = @Societa
      AND CLIENTE_FORNITORE = 'F'
      AND CODICE = @NuovoCodice
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('BaCliFor ha gia il fornitore 99008. Cambia @NuovoCodice.', 16, 1)
        RETURN
    END

IF EXISTS (
    SELECT 1
    FROM dbo.BaCliFor
    WHERE PARTITA_IVA = @Piva
)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Partita IVA 99008000001 gia presente. Cambia @Piva.', 16, 1)
        RETURN
    END

SELECT TOP (1)
    @TplCodice = v.CODICE,
    @TplFornitore = v.FORNITORE_CODICE
FROM dbo.T2BaseVettori v
INNER JOIN dbo.BaCliFor b
    ON b.SOCIETA = v.SOCIETA
   AND b.CLIENTE_FORNITORE = v.FORNITORE_CLIFOR
   AND b.CODICE = v.FORNITORE_CODICE
WHERE v.SOCIETA = @Societa
  AND v.ATTIVO = 'S'
  AND v.FORNITORE_CLIFOR = 'F'
  AND NULLIF(RTRIM(v.RAGIONE_SOCIALE), N'') IS NOT NULL
ORDER BY v.CODICE DESC

IF @TplCodice IS NULL
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('Nessun T2BaseVettori attivo con fornitore BaCliFor da usare come modello.', 16, 1)
        RETURN
    END

BEGIN TRY
    BEGIN TRANSACTION

IF OBJECT_ID('tempdb..#tplFor') IS NOT NULL DROP TABLE #tplFor
SELECT *
INTO #tplFor
FROM dbo.BaCliFor
WHERE SOCIETA = @Societa
  AND CLIENTE_FORNITORE = 'F'
  AND CODICE = @TplFornitore

IF NOT EXISTS (SELECT 1 FROM #tplFor)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('BaCliFor modello del fornitore non trovato.', 16, 1)
        RETURN
    END

UPDATE #tplFor
SET CODICE = @NuovoCodice,
    CLIENTE_FORNITORE = 'F',
    RAGIONE_SOCIALE = @Ragione,
    PARTITA_IVA = @Piva,
    CODICE_FISCALE = @CodiceFiscale,
    ATTIVO = 'S'

SELECT @cols = STUFF((
    SELECT ',' + QUOTENAME(c.name)
    FROM sys.columns c
    WHERE c.object_id = OBJECT_ID(N'dbo.BaCliFor')
      AND c.is_identity = 0
      AND c.is_computed = 0
      AND c.system_type_id <> 189
    ORDER BY c.column_id
    FOR XML PATH(''), TYPE
).value('.', 'nvarchar(max)'), 1, 1, N'')

SET @sql = N'INSERT INTO dbo.BaCliFor (' + @cols + N') SELECT ' + @cols + N' FROM #tplFor'
EXEC sys.sp_executesql @sql

IF OBJECT_ID('tempdb..#tplVet') IS NOT NULL DROP TABLE #tplVet
SELECT *
INTO #tplVet
FROM dbo.T2BaseVettori
WHERE SOCIETA = @Societa
  AND CODICE = @TplCodice

IF NOT EXISTS (SELECT 1 FROM #tplVet)
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
        RAISERROR('T2BaseVettori modello non trovato.', 16, 1)
        RETURN
    END

UPDATE #tplVet
SET CODICE = @NuovoCodice,
    FORNITORE_CLIFOR = 'F',
    FORNITORE_CODICE = @NuovoCodice,
    ATTIVO = 'S',
    RAGIONE_SOCIALE = @Ragione,
    INDIRIZZO = N'VIA TEST 8',
    LOCALITA = N'BARI',
    PROVINCIA = 'BA',
    TELEFONO = '08000099008',
    CELLULARE = '33300099008',
    E_MAIL = @Email,
    E_MAIL_CERTIFICATA = @Pec,
    INSERT_DATA_ORA = DATEADD(HOUR, 2, GETDATE()),
    UPDATE_DATA_ORA = DATEADD(HOUR, 2, GETDATE())

SELECT @cols = STUFF((
    SELECT ',' + QUOTENAME(c.name)
    FROM sys.columns c
    WHERE c.object_id = OBJECT_ID(N'dbo.T2BaseVettori')
      AND c.is_identity = 0
      AND c.is_computed = 0
      AND c.system_type_id <> 189
    ORDER BY c.column_id
    FOR XML PATH(''), TYPE
).value('.', 'nvarchar(max)'), 1, 1, N'')

SET @sql = N'INSERT INTO dbo.T2BaseVettori (' + @cols + N') SELECT ' + @cols + N' FROM #tplVet'
EXEC sys.sp_executesql @sql

    COMMIT TRANSACTION
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION
    SET @ErrMsg = LEFT(ERROR_MESSAGE(), 2048)
    RAISERROR(@ErrMsg, 16, 1)
    RETURN
END CATCH

SELECT
    tbvt.CODICE,
    tbvt.RAGIONE_SOCIALE,
    tbvt.E_MAIL,
    tbvt.E_MAIL_CERTIFICATA,
    tbvt.ATTIVO,
    tbvt.INSERT_DATA_ORA,
    tbvt.UPDATE_DATA_ORA,
    b.PARTITA_IVA,
    b.CODICE_FISCALE
FROM dbo.T2BaseVettori tbvt
LEFT JOIN dbo.BaCliFor b
    ON b.SOCIETA = tbvt.SOCIETA
   AND b.CLIENTE_FORNITORE = tbvt.FORNITORE_CLIFOR
   AND b.CODICE = tbvt.FORNITORE_CODICE
WHERE tbvt.SOCIETA = @Societa
  AND tbvt.CODICE IN (@CodiceOrigine, @NuovoCodice)
ORDER BY tbvt.CODICE
