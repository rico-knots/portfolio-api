/* =====================================================================
   EventDesk - uitbreiding testdata (SQL Server / T-SQL)
   Draai na 01 en 02 (en eventueel na je eigen DML-script).
   Alles wordt opgezocht op naam/titel of via SCOPE_IDENTITY(), dus het
   script is niet afhankelijk van vaste identity-waarden.
   Het script stopt zelf als de uitbreiding al geladen is.
   Nieuw: 1 locatie, 5 activiteiten, 8 deelnemers, 8 betalingen,
          18 aanmeldingen, 5 contactkanalen (45 records).

   Hoofdscenario voor het transactiescript: 'Masterclass Data Science'
   - capaciteit 3, al 3 bevestigd (VOL), wachtlijst: Mohamed (1), Rosa (2)
   ===================================================================== */
USE EventDesk;
GO

IF EXISTS (SELECT 1 FROM Activiteit WHERE titel = 'Masterclass Data Science')
    BEGIN
        PRINT 'Uitbreiding is al geladen; script gestopt.';
        RETURN;
    END;

/* ---------- Locatie (1) ---------- */
INSERT INTO Locatie (loc_naam, loc_adres, loc_cap)
VALUES ('Collegezaal C2', 'Campuslaan 9, Amsterdam', 120);

/* ---------- Activiteit (5) ---------- */
INSERT INTO Activiteit (titel, beschrijving, startmoment, eindmoment, act_capaciteit, activiteitsvorm, voorwaarde, vervolg, loc_id) VALUES
                                                                                                                                        ('Masterclass Data Science',
                                                                                                                                         'Verdiepende masterclass met een beperkt aantal plekken',
                                                                                                                                         '2027-03-02T13:00:00', '2027-03-02T17:00:00', 3, 'Workshop', NULL, NULL,
                                                                                                                                         (SELECT loc_id FROM Locatie WHERE loc_naam = 'Studio 0.05')),
                                                                                                                                        ('Sollicitatietraining',
                                                                                                                                         'Oefenen met sollicitatiegesprekken',
                                                                                                                                         '2027-03-09T10:00:00', '2027-03-09T12:00:00', 2, 'Workshop', NULL, NULL,
                                                                                                                                         (SELECT loc_id FROM Locatie WHERE loc_naam = 'Innovation Lab')),
                                                                                                                                        ('Webinar Studiekeuze',
                                                                                                                                         'Gratis online informatiebijeenkomst over studiekeuze',
                                                                                                                                         '2027-03-16T19:00:00', '2027-03-16T20:00:00', 200, 'Hybride bijeenkomst', NULL, NULL,
                                                                                                                                         (SELECT loc_id FROM Locatie WHERE loc_naam = 'Online (Teams)')),
                                                                                                                                        ('Gastlezing Duurzame IT',
                                                                                                                                         'Gastspreker over duurzaamheid in de IT',
                                                                                                                                         '2027-03-23T15:00:00', '2027-03-23T17:00:00', 120, 'Gastlezing', NULL, NULL,
                                                                                                                                         (SELECT loc_id FROM Locatie WHERE loc_naam = 'Collegezaal C2')),
                                                                                                                                        ('Hackathon Weekend',
                                                                                                                                         'Drie dagen samen een oplossing bouwen',
                                                                                                                                         '2027-04-10T09:00:00', '2027-04-12T17:00:00', 40, 'Meerdaagse training',
                                                                                                                                         (SELECT act_code FROM Activiteit WHERE titel = 'Gevorderde SQL'), NULL,
                                                                                                                                         (SELECT loc_id FROM Locatie WHERE loc_naam = 'Aula Hoofdgebouw'));

/* ---------- Deelnemer (8) ---------- */
INSERT INTO Deelnemer (voornaam, achternaam, geboortedatum, geslacht, adres, type, studentnr, functie, organisatie) VALUES
                                                                                                                        ('Lotte',    'Hendriks', '20040220', 'Female', 'Brinkstraat 3, Amersfoort',  'Student',    2300106, NULL,             NULL),
                                                                                                                        ('Mohamed',  'Yilmaz',   '20020611', 'Male',   'Wilhelminaplein 8, Utrecht', 'Student',    2300107, NULL,             NULL),
                                                                                                                        ('Nina',     'Vos',      '19821004', 'Female', 'Beatrixlaan 15, Hilversum',  'Medewerker', NULL,    'Examencommissie', NULL),
                                                                                                                        ('Oscar',    'Brouwer',  '19760129', 'Male',   'Emmastraat 22, Leiden',      'Medewerker', NULL,    'Onderzoeker',     NULL),
                                                                                                                        ('Priya',    'Sharma',   '19930917', 'Female', 'Zuidas 100, Amsterdam',      'Extern',     NULL,    NULL,              'Studievereniging Compass'),
                                                                                                                        ('Quinten',  'de Groot', '19870403', 'Male',   'Rijnkade 7, Arnhem',         'Extern',     NULL,    NULL,              'TechStart BV'),
                                                                                                                        ('Rosa',     'Kok',      '20031212', 'Female', 'Tulpstraat 14, Zaandam',     'Student',    2300108, NULL,             NULL),
                                                                                                                        ('Sem',      'Bos',      '20010325', 'Male',   'Bergweg 19, Rotterdam',      'Student',    2300109, NULL,             NULL);

/* ---------- ContactKanaal (5) ----------
   Bewust ontbrekend: Lotte, Mohamed, Quinten en Sem hebben GEEN contactgegevens;
   Nina en Rosa alleen e-mail; Priya alleen telefoon. */
INSERT INTO ContactKanaal (dnr, kanaal, waarde) VALUES
                                                    ((SELECT dnr FROM Deelnemer WHERE achternaam = 'Vos'),     'Email',    'n.vos@school.example.nl'),
                                                    ((SELECT dnr FROM Deelnemer WHERE achternaam = 'Brouwer'), 'Email',    'o.brouwer@school.example.nl'),
                                                    ((SELECT dnr FROM Deelnemer WHERE achternaam = 'Brouwer'), 'Telefoon', '0644455566'),
                                                    ((SELECT dnr FROM Deelnemer WHERE achternaam = 'Sharma'),  'Telefoon', '0633344455'),
                                                    ((SELECT dnr FROM Deelnemer WHERE achternaam = 'Kok'),     'Email',    'rosa.kok@student.example.nl');

/* ---------- Variabelen voor ID's die we net hebben aangemaakt ---------- */
DECLARE @act_master  INT = (SELECT act_code FROM Activiteit WHERE titel = 'Masterclass Data Science');
DECLARE @act_sollic  INT = (SELECT act_code FROM Activiteit WHERE titel = 'Sollicitatietraining');
DECLARE @act_webinar INT = (SELECT act_code FROM Activiteit WHERE titel = 'Webinar Studiekeuze');
DECLARE @act_hack    INT = (SELECT act_code FROM Activiteit WHERE titel = 'Hackathon Weekend');
DECLARE @b_a INT, @b_b INT, @b_c INT, @b_d INT, @b_e INT, @b_f INT, @b_g INT, @b_h INT;

/* ---------- Betaling (8): verschillende vormen, ook NULL ---------- */
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261203', 45.00, 'Wero');
SET @b_a = SCOPE_IDENTITY();   -- Masterclass: Anna
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261203', 45.00, 'Paypal');
SET @b_b = SCOPE_IDENTITY();   -- Masterclass: Bram
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261204', 45.00, 'Cash');
SET @b_c = SCOPE_IDENTITY();   -- Masterclass: Lotte
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261204', 45.00, 'Wero');
SET @b_d = SCOPE_IDENTITY();   -- Masterclass: Hugo (later geannuleerd, nog NIET terugbetaald)
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261205', 20.00, 'Wero');
SET @b_e = SCOPE_IDENTITY();   -- Sollicitatietraining: Eva
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261205', 20.00, 'Paypal');
SET @b_f = SCOPE_IDENTITY();   -- Sollicitatietraining: Oscar
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261206', 75.00, 'Paypal');
SET @b_g = SCOPE_IDENTITY();   -- Hackathon: Rosa
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES ('20261206', 75.00, NULL);
SET @b_h = SCOPE_IDENTITY();   -- Hackathon: Sem (betaalvorm onbekend: NULL)

/* ---------- Aanmelding (18) ---------- */
-- Masterclass Data Science (cap 3): 3 bevestigd = VOL, 2 geannuleerd, 2 op de wachtlijst
INSERT INTO Aanmelding (act_code, dnr, aanm_datum, aanm_status, wachtlijst_pos, betaling_id) VALUES
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Anna'    AND achternaam = 'de Vries'), '20261203', 'Bevestigd',   NULL, @b_a),
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Bram'    AND achternaam = 'Jansen'),   '20261203', 'Bevestigd',   NULL, @b_b),
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Hendriks'),                          '20261204', 'Bevestigd',   NULL, @b_c),
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Hugo'    AND achternaam = 'de Boer'),  '20261204', 'Geannuleerd', NULL, @b_d),  -- geannuleerd, wel betaald
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Vos'),                               '20261204', 'Geannuleerd', NULL, NULL),  -- geannuleerd, niet betaald
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Yilmaz'),                            '20261205', 'Wachtlijst',  1,    NULL),
                                                                                                 (@act_master, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Kok'),                               '20261205', 'Wachtlijst',  2,    NULL);

-- Sollicitatietraining (cap 2): 2 bevestigd = VOL, 1 op de wachtlijst (reserve-scenario)
INSERT INTO Aanmelding (act_code, dnr, aanm_datum, aanm_status, wachtlijst_pos, betaling_id) VALUES
                                                                                                 (@act_sollic, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Eva' AND achternaam = 'Smit'), '20261205', 'Bevestigd',  NULL, @b_e),
                                                                                                 (@act_sollic, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Brouwer'),                   '20261205', 'Bevestigd',  NULL, @b_f),
                                                                                                 (@act_sollic, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Sharma'),                    '20261206', 'Wachtlijst', 1,    NULL);

-- Webinar Studiekeuze (gratis, hybride): geen betalingen
INSERT INTO Aanmelding (act_code, dnr, aanm_datum, aanm_status, wachtlijst_pos, betaling_id) VALUES
                                                                                                 (@act_webinar, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Gina' AND achternaam = 'Mulder'), '20261206', 'Bevestigd', NULL, NULL),
                                                                                                 (@act_webinar, (SELECT dnr FROM Deelnemer WHERE voornaam = 'Jan'  AND achternaam = 'Peters'), '20261206', 'Bevestigd', NULL, NULL),
                                                                                                 (@act_webinar, (SELECT dnr FROM Deelnemer WHERE achternaam = 'de Groot'),                     '20261207', 'Bevestigd', NULL, NULL),
                                                                                                 (@act_webinar, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Bos'),                          '20261207', 'Bevestigd', NULL, NULL);

-- Hackathon Weekend: betaald, openstaand (geen betaling) en geannuleerd
INSERT INTO Aanmelding (act_code, dnr, aanm_datum, aanm_status, wachtlijst_pos, betaling_id) VALUES
                                                                                                 (@act_hack, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Kok'),     '20261206', 'Bevestigd',   NULL, @b_g),
                                                                                                 (@act_hack, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Bos'),     '20261206', 'Bevestigd',   NULL, @b_h),
                                                                                                 (@act_hack, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Yilmaz'),  '20261207', 'Bevestigd',   NULL, NULL),   -- nog niet betaald
                                                                                                 (@act_hack, (SELECT dnr FROM Deelnemer WHERE achternaam = 'Sharma'),  '20261207', 'Geannuleerd', NULL, NULL);
GO

/* ---------- Controle ---------- */
SELECT 'Locatie' AS tabel, COUNT(*) AS aantal FROM Locatie
UNION ALL SELECT 'Activiteit',    COUNT(*) FROM Activiteit
UNION ALL SELECT 'Deelnemer',     COUNT(*) FROM Deelnemer
UNION ALL SELECT 'Betaling',      COUNT(*) FROM Betaling
UNION ALL SELECT 'Aanmelding',    COUNT(*) FROM Aanmelding
UNION ALL SELECT 'ContactKanaal', COUNT(*) FROM ContactKanaal;

-- Beginsituatie transactiescenario: moet 3 bevestigd (= capaciteit 3) en 2 op de wachtlijst tonen
SELECT a.titel, a.act_capaciteit, m.aanm_status, m.wachtlijst_pos, d.voornaam
FROM Activiteit a
         JOIN Aanmelding m ON m.act_code = a.act_code
         JOIN Deelnemer d  ON d.dnr = m.dnr
WHERE a.titel = 'Masterclass Data Science'
ORDER BY m.aanm_status, m.wachtlijst_pos;