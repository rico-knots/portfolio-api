-- CREATE DATABASE EventDesk;    
USE EventDesk;

CREATE TABLE Locatie (
    loc_id    INT IDENTITY(1,1) PRIMARY KEY,
    loc_naam  VARCHAR(100) NOT NULL,
    loc_adres VARCHAR(100) NOT NULL UNIQUE,
    loc_cap   INT NOT NULL,
    CONSTRAINT ck_loc_cap CHECK (loc_cap > 0)
);

CREATE TABLE Activiteit (
    act_code        INT IDENTITY(1,1) PRIMARY KEY,
    titel           VARCHAR(100) NOT NULL,
    beschrijving    VARCHAR(255) NOT NULL,
    startmoment     DATETIME2(0) NOT NULL,
    eindmoment      DATETIME2(0) NOT NULL,
    act_capaciteit  INT NOT NULL,
    activiteitsvorm VARCHAR(30) NOT NULL,
    voorwaarde      INT NULL,
    vervolg         INT NULL,
    loc_id          INT NOT NULL,
    
    FOREIGN KEY (voorwaarde) REFERENCES Activiteit(act_code),
    FOREIGN KEY (vervolg)    REFERENCES Activiteit(act_code),
    FOREIGN KEY (loc_id)     REFERENCES Locatie(loc_id),

    CONSTRAINT ck_act_periode    CHECK (eindmoment > startmoment),
    CONSTRAINT ck_act_capaciteit CHECK (act_capaciteit > 0),
    CONSTRAINT ck_act_zelfverwijzing CHECK (voorwaarde <> act_code AND vervolg <> act_code),
    CONSTRAINT ck_activiteitsvorm CHECK (activiteitsvorm IN ('Workshop', 'Gastlezing', 'Hybride bijeenkomst'))
);

CREATE TABLE Deelnemer (
    dnr           INT IDENTITY(1,1) PRIMARY KEY,
    voornaam      VARCHAR(50) NOT NULL,
    achternaam    VARCHAR(50) NOT NULL,
    geboortedatum DATE NOT NULL,
    geslacht      VARCHAR(10) NOT NULL,
    adres         VARCHAR(50) NOT NULL,
    type          VARCHAR(20) NOT NULL,
    studentnr     INT NULL,
    functie       VARCHAR(50) NULL,
    organisatie   VARCHAR(50) NULL,
    
    -- Microsoft sql versie van ENUM()
    CONSTRAINT ck_enum_geslacht CHECK (geslacht IN ('Male', 'Female')),
    CONSTRAINT ck_enum_type     CHECK (type IN ('Student', 'Medewerker', 'Extern')),
    CONSTRAINT ck_geboortedatum CHECK (geboortedatum <= GETDATE()),

    -- Check de polymophism van de UML als check, bv type = student als een studentnr is maar geen functie of arganisatie
    CONSTRAINT ck_type_velden CHECK (
       (type = 'Student'    AND studentnr IS NOT NULL AND functie IS NULL     AND organisatie IS NULL)
           OR (type = 'Medewerker' AND studentnr IS NULL     AND functie IS NOT NULL)
           OR (type = 'Extern'     AND studentnr IS NULL     AND organisatie IS NOT NULL)
       )
);

CREATE TABLE Betaling (
    betaling_id   INT IDENTITY(1,1) PRIMARY KEY,
    bet_datum     DATE NOT NULL,
    bet_ontvangen DECIMAL(10,2) NOT NULL,
    bet_vorm      VARCHAR(20) NULL,
    -- Weer ENUM
    CONSTRAINT ck_bet_vorm      CHECK (bet_vorm IN ('Paypal', 'Wero', 'Cash')),
    CONSTRAINT ck_bet_ontvangen CHECK (bet_ontvangen > 0)
);

CREATE TABLE Aanmelding (
    act_code       INT NOT NULL,
    dnr            INT NOT NULL,
    aanm_datum     DATE NOT NULL,
    aanm_status    VARCHAR(20) NOT NULL,
    wachtlijst_pos INT NULL,
    betaling_id    INT,
    
    PRIMARY KEY (act_code, dnr),
    FOREIGN KEY (act_code)    REFERENCES Activiteit(act_code),
    FOREIGN KEY (dnr)         REFERENCES Deelnemer(dnr),
    FOREIGN KEY (betaling_id) REFERENCES Betaling(betaling_id),
    
    CONSTRAINT ck_aanm_status CHECK (aanm_status IN ('Bevestigd', 'Wachtlijst', 'Geannuleerd')),
    CONSTRAINT ck_aanm_wl_pos CHECK (wachtlijst_pos > 0),
    
    CONSTRAINT ck_aanm_wachtlijst CHECK (
        (aanm_status = 'Wachtlijst' AND wachtlijst_pos IS NOT NULL)
            OR (aanm_status <> 'Wachtlijst' AND wachtlijst_pos IS NULL)
        )
);

-- Unique constraint met een WHERE, zo kunnen er voor deze velden wel meerdere NULL waarden zijn, maar geen duplicate non-null waarden.
CREATE UNIQUE INDEX unique_aanm_betaling ON Aanmelding(betaling_id) WHERE betaling_id IS NOT NULL;
CREATE UNIQUE INDEX unique_aanm_wachtlijst ON Aanmelding(act_code, wachtlijst_pos) WHERE wachtlijst_pos IS NOT NULL;

CREATE TABLE ContactKanaal (
    dnr     INT NOT NULL,
    kanaal  VARCHAR(20) NOT NULL,
    waarde  VARCHAR(100) NOT NULL,
    
    PRIMARY KEY (dnr, kanaal),
    FOREIGN KEY (dnr) REFERENCES Deelnemer(dnr),
    CONSTRAINT ck_ck_kanaal CHECK (kanaal IN ('Email', 'Telefoon'))
);