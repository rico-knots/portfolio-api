/* =====================================================================
   EventDesk - testdata (SQL Server / T-SQL)
   Draai dit op een VERSE database (direct na 01_create_eventdesk.sql):
   de scripts verwijzen naar identity-waarden 1, 2, 3, ...
   Totaal: 56 records.
   ===================================================================== */
USE EventDesk;

/* ---------- Locatie (5) ---------- */
INSERT INTO Locatie (loc_naam, loc_adres, loc_cap) VALUES
    ('Aula Hoofdgebouw', 'Campuslaan 1, Amsterdam',            300),  -- 1
    ('Lokaal B2.14',     'Campuslaan 3, Amsterdam',             30),  -- 2
    ('Innovation Lab',   'Science Park 12, Amsterdam',          20),  -- 3
    ('Online (Teams)',   'https://teams.example.nl/eventdesk', 500),  -- 4
    ('Studio 0.05',      'Campuslaan 5, Amsterdam',             12);  -- 5

/* ---------- Activiteit (8) ---------- */
-- voorwaarde/vervolg eerst NULL; relaties volgen via UPDATE (een vervolg verwijst vooruit)
INSERT INTO Activiteit (titel, beschrijving, startmoment, eindmoment, act_capaciteit, activiteitsvorm, voorwaarde, vervolg, loc_id) VALUES
    ('Intro SQL Workshop',        'Basis van SQL voor beginners',     '2026-12-02T09:00:00', '2026-12-02T12:00:00',  25, 'Workshop',            NULL, NULL, 2),  -- 1
    ('Gevorderde SQL',            'Joins en subselects verdiepen',    '2026-12-09T09:00:00', '2026-12-09T12:00:00',  20, 'Workshop',            NULL, NULL, 3),  -- 2
    ('Gastlezing AI in Onderwijs','Gastspreker over AI en onderwijs', '2026-12-10T15:00:00', '2026-12-10T17:00:00', 250, 'Gastlezing',          NULL, NULL, 1),  -- 3
    ('Hybride Meetup Data',       'Meetup op locatie en online',      '2026-12-15T18:00:00', '2026-12-15T20:00:00', 100, 'Hybride bijeenkomst', NULL, NULL, 4),  -- 4
    ('Meerdaagse Data Training',  'Drie dagen data-analyse',          '2027-01-12T09:00:00', '2027-01-14T17:00:00',  12, 'Meerdaagse training', NULL, NULL, 5),  -- 5
    ('Onderzoeksvaardigheden',    'Introductie onderzoek doen',       '2027-01-20T13:00:00', '2027-01-20T16:00:00',  30, 'Workshop',            NULL, NULL, 2),  -- 6
    ('Pitch Training',            'Presenteren voor beginners',       '2027-02-03T10:00:00', '2027-02-03T12:00:00',  15, 'Workshop',            NULL, NULL, 3),  -- 7
    ('Alumni Netwerkborrel',      'Informele borrel',                 '2027-02-10T17:00:00', '2027-02-10T19:00:00',  60, 'Hybride bijeenkomst', NULL, NULL, 1);  -- 8

UPDATE Activiteit SET vervolg    = 2 WHERE act_code = 1;  -- Intro SQL    -> vervolg Gevorderde SQL
UPDATE Activiteit SET voorwaarde = 1, vervolg = 5 WHERE act_code = 2;  -- Gevorderd: voorwaarde Intro, vervolg Data Training
UPDATE Activiteit SET voorwaarde = 2 WHERE act_code = 5;  -- Data Training: voorwaarde Gevorderde SQL

/* ---------- Deelnemer (11) ---------- */
-- Student: studentnr verplicht | Medewerker: functie verplicht | Extern: organisatie verplicht
INSERT INTO Deelnemer (voornaam, achternaam, geboortedatum, geslacht, adres, type, studentnr, functie, organisatie) VALUES
    ('Anna',    'de Vries',  '20030412', 'Female', 'Damstraat 12, Amsterdam',  'Student',    2300101, NULL,                 NULL),            -- 1
    ('Bram',    'Jansen',    '20020930', 'Male',   'Kerkweg 4, Utrecht',       'Student',    2300102, NULL,                 NULL),            -- 2
    ('Chantal', 'Bakker',    '20040115', 'Female', 'Lindelaan 8, Haarlem',     'Student',    2300103, NULL,                 NULL),            -- 3
    ('Daan',    'Visser',    '19850621', 'Male',   'Parkweg 21, Amstelveen',   'Medewerker', NULL,    'Docent Informatica', NULL),            -- 4
    ('Eva',     'Smit',      '19791102', 'Female', 'Beukenlaan 5, Diemen',     'Medewerker', NULL,    'Studieadviseur',     NULL),            -- 5
    ('Farid',   'El Amrani', '19900318', 'Male',   'Havenstraat 9, Zaandam',   'Extern',     NULL,    NULL,                 'DataCorp BV'),   -- 6
    ('Gina',    'Mulder',    '19880707', 'Female', 'Molenpad 2, Hoorn',        'Extern',     NULL,    NULL,                 'Onderwijsraad'), -- 7
    ('Hugo',    'de Boer',   '20030825', 'Male',   'Stationsweg 17, Weesp',    'Student',    2300104, NULL,                 NULL),            -- 8
    ('Iris',    'van Dijk',  '20011205', 'Female', 'Kanaalstraat 30, Almere',  'Student',    2300105, NULL,                 NULL),            -- 9
    ('Jan',     'Peters',    '19950509', 'Male',   'Dorpsstraat 6, Purmerend', 'Extern',     NULL,    NULL,                 'Zelfstandig'),   -- 10
    ('Kees',    'Willems',   '19990114', 'Male',   'Singel 44, Amsterdam',     'Extern',     NULL,    NULL,                 'Gemeente Amsterdam'); -- 11 (geen aanmeldingen)

/* ---------- Betaling (6) ---------- */
INSERT INTO Betaling (bet_datum, bet_ontvangen, bet_vorm) VALUES
    ('20261125',  25.00, 'Paypal'),  -- 1
    ('20261126',  25.00, 'Wero'),    -- 2
    ('20261128', 150.00, 'Wero'),    -- 3
    ('20261201',  10.00, 'Cash'),    -- 4
    ('20261202', 150.00, NULL),      -- 5 (bet_vorm onbekend: NULL toegestaan)
    ('20261203',  15.00, 'Paypal');  -- 6 (hoort bij GEEN aanmelding: handig voor DELETE-test)

/* ---------- Aanmelding (16) ---------- */
INSERT INTO Aanmelding (act_code, dnr, aanm_datum, aanm_status, wachtlijst_pos, betaling_id) VALUES
    (1, 1,  '20261120', 'Bevestigd',   NULL, NULL),
    (1, 2,  '20261121', 'Bevestigd',   NULL, NULL),
    (1, 3,  '20261122', 'Bevestigd',   NULL, NULL),
    (1, 4,  '20261123', 'Bevestigd',   NULL, NULL),
    (2, 1,  '20261125', 'Bevestigd',   NULL, 1),
    (2, 2,  '20261126', 'Bevestigd',   NULL, 2),
    (2, 8,  '20261127', 'Wachtlijst',  1,    NULL),
    (2, 9,  '20261128', 'Wachtlijst',  2,    NULL),
    (3, 4,  '20261130', 'Bevestigd',   NULL, NULL),
    (3, 5,  '20261201', 'Geannuleerd', NULL, NULL),
    (4, 6,  '20261201', 'Bevestigd',   NULL, 4),
    (5, 6,  '20261202', 'Bevestigd',   NULL, 3),
    (5, 7,  '20261202', 'Bevestigd',   NULL, 5),
    (5, 10, '20261203', 'Wachtlijst',  1,    NULL),
    (7, 3,  '20261203', 'Bevestigd',   NULL, NULL);

-- Test van DEFAULT: aanm_datum weggelaten -> vandaag
INSERT INTO Aanmelding (act_code, dnr, aanm_status) VALUES (4, 1, 'Bevestigd');

/* ---------- ContactKanaal (11) ---------- */
INSERT INTO ContactKanaal (dnr, kanaal, waarde) VALUES
    (1, 'Email',    'anna.devries@student.example.nl'),
    (1, 'Telefoon', '0612345678'),
    (2, 'Email',    'bram.jansen@student.example.nl'),
    (3, 'Email',    'chantal.bakker@student.example.nl'),
    (4, 'Email',    'd.visser@school.example.nl'),
    (4, 'Telefoon', '0611122233'),
    (5, 'Email',    'e.smit@school.example.nl'),
    (6, 'Email',    'farid@datacorp.example.com'),
    (6, 'Telefoon', '0687654321'),
    (7, 'Telefoon', '0655566677'),
    (8, 'Email',    'hugo.deboer@student.example.nl');
GO

/* Controle: aantal records per tabel */
SELECT 'Locatie' AS tabel, COUNT(*) AS aantal FROM Locatie
UNION ALL SELECT 'Activiteit',   COUNT(*) FROM Activiteit
UNION ALL SELECT 'Deelnemer',    COUNT(*) FROM Deelnemer
UNION ALL SELECT 'Betaling',     COUNT(*) FROM Betaling
UNION ALL SELECT 'Aanmelding',   COUNT(*) FROM Aanmelding
UNION ALL SELECT 'ContactKanaal',COUNT(*) FROM ContactKanaal;
