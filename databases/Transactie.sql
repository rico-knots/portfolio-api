USE EventDesk;

DECLARE @act_code    INT = (SELECT act_code FROM Activiteit WHERE titel = 'Masterclass Data Science');
DECLARE @dnr         INT = (SELECT dnr FROM Deelnemer WHERE achternaam = 'Yilmaz');   -- Mohamed, wachtlijst 1
DECLARE @dnr_annuleer INT = (SELECT dnr FROM Deelnemer WHERE achternaam = 'de Vries' AND voornaam = 'Anna');
DECLARE @betaling_id INT;

/* =====================================================================
   BEGINSITUATIE (screenshot 1): Masterclass is vol (3 van 3 bevestigd)
   ===================================================================== */
PRINT '=== BEGINSITUATIE ===';
SELECT d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
FROM Aanmelding m JOIN Deelnemer d ON d.dnr = m.dnr
WHERE m.act_code = @act_code
ORDER BY m.aanm_status, m.wachtlijst_pos;
SELECT COUNT(*) AS aantal_betalingen FROM Betaling;

/* =====================================================================
   RUN 1 - FOUTPAD: activiteit is vol, dus de transactie moet ROLLBACK doen
   ===================================================================== */
PRINT '=== RUN 1: wachtlijst omzetten terwijl de activiteit vol is ===';
-- Isolation: SERIALIZABLE voorkomt dat twee gelijktijdige transacties
-- allebei de laatste plek "zien" en toewijzen (casus: gelijktijdige aanmeldingen).
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Stap 1: betaling registreren
    INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm)
    VALUES (CAST(GETDATE() AS DATE), 45.00, 'Wero');
    SET @betaling_id = SCOPE_IDENTITY();

    -- Stap 2: wachtlijst-aanmelding omzetten naar bevestigd en aan de betaling koppelen
    UPDATE Aanmelding
    SET aanm_status = 'Bevestigd', wachtlijst_pos = NULL, betaling_id = @betaling_id
    WHERE act_code = @act_code AND dnr = @dnr AND aanm_status = 'Wachtlijst';

    -- BR1: er moet precies 1 rij zijn omgezet
    IF @@ROWCOUNT = 0
        THROW 50001, 'Deelnemer staat niet op de wachtlijst van deze activiteit.', 1;

    -- Stap 3: overige wachtlijstposities één plek opschuiven
    UPDATE Aanmelding
    SET wachtlijst_pos = wachtlijst_pos - 1
    WHERE act_code = @act_code AND aanm_status = 'Wachtlijst';

    -- BR2: capaciteitscontrole NA de wijzigingen, binnen dezelfde transactie
    IF (SELECT COUNT(*) FROM Aanmelding
        WHERE act_code = @act_code AND aanm_status = 'Bevestigd')
        > (SELECT act_capaciteit FROM Activiteit WHERE act_code = @act_code)
        THROW 50002, 'Capaciteit overschreden: er is geen vrije plek meer.', 1;

    COMMIT TRANSACTION;
    PRINT 'COMMIT: wachtlijstplek is omgezet naar aanmelding.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'ROLLBACK: ' + ERROR_MESSAGE();
END CATCH;

-- Situatie na run 1 (screenshot 2): identiek aan de beginsituatie, geen nieuwe betaling
PRINT '=== NA RUN 1 (ROLLBACK): zelfde als beginsituatie ===';
SELECT d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
FROM Aanmelding m JOIN Deelnemer d ON d.dnr = m.dnr
WHERE m.act_code = @act_code
ORDER BY m.aanm_status, m.wachtlijst_pos;
SELECT COUNT(*) AS aantal_betalingen FROM Betaling;   -- zelfde aantal als in de beginsituatie

/* =====================================================================
   VOORBEREIDING RUN 2: Anna annuleert, er komt een plek vrij
   (eigen statement; terugbetaling van haar betaling valt buiten dit scenario)
   ===================================================================== */
PRINT '=== Anna annuleert: er komt een plek vrij ===';
UPDATE Aanmelding
SET aanm_status = 'Geannuleerd'
WHERE act_code = @act_code AND dnr = @dnr_annuleer;

SELECT d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
FROM Aanmelding m JOIN Deelnemer d ON d.dnr = m.dnr
WHERE m.act_code = @act_code
ORDER BY m.aanm_status, m.wachtlijst_pos;

/* =====================================================================
   RUN 2 - SUCCESPAD: er is een plek vrij, dus de transactie doet COMMIT
   ===================================================================== */
PRINT '=== RUN 2: wachtlijst omzetten met een vrije plek ===';
BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm)
    VALUES (CAST(GETDATE() AS DATE), 45.00, 'Wero');
    SET @betaling_id = SCOPE_IDENTITY();

    UPDATE Aanmelding
    SET aanm_status = 'Bevestigd', wachtlijst_pos = NULL, betaling_id = @betaling_id
    WHERE act_code = @act_code AND dnr = @dnr AND aanm_status = 'Wachtlijst';

    IF @@ROWCOUNT = 0
        THROW 50001, 'Deelnemer staat niet op de wachtlijst van deze activiteit.', 1;

    UPDATE Aanmelding
    SET wachtlijst_pos = wachtlijst_pos - 1
    WHERE act_code = @act_code AND aanm_status = 'Wachtlijst';

    IF (SELECT COUNT(*) FROM Aanmelding
        WHERE act_code = @act_code AND aanm_status = 'Bevestigd')
        > (SELECT act_capaciteit FROM Activiteit WHERE act_code = @act_code)
        THROW 50002, 'Capaciteit overschreden: er is geen vrije plek meer.', 1;

    COMMIT TRANSACTION;
    PRINT 'COMMIT: wachtlijstplek is omgezet naar aanmelding.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'ROLLBACK: ' + ERROR_MESSAGE();
END CATCH;

-- Situatie na run 2 (screenshot 3): Mohamed bevestigd met betaling, Rosa nu wachtlijst 1
PRINT '=== NA RUN 2 (COMMIT) ===';
SELECT d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
FROM Aanmelding m JOIN Deelnemer d ON d.dnr = m.dnr
WHERE m.act_code = @act_code
ORDER BY m.aanm_status, m.wachtlijst_pos;
SELECT COUNT(*) AS aantal_betalingen FROM Betaling;   -- precies 1 meer dan na run 1

-- Zet het isolatieniveau terug naar de standaardinstelling
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;