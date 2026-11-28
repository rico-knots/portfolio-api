CREATE DATABASE EventDesk;    
USE EventDesk;

CREATE TABLE Locatie (
    loc_id    INT IDENTITY(1,1) PRIMARY KEY,
    loc_naam  VARCHAR(100) NOT NULL,
    loc_adres VARCHAR(100) NOT NULL UNIQUE,
    -- BR: een locatie heeft een capaciteit (minimaal 1 plek)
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
    
    CONSTRAINT fk_act_voorwaarde FOREIGN KEY (voorwaarde) REFERENCES Activiteit(act_code),
    CONSTRAINT fk_act_vervolg    FOREIGN KEY (vervolg)    REFERENCES Activiteit(act_code),
    CONSTRAINT fk_act_locatie    FOREIGN KEY (loc_id)     REFERENCES Locatie(loc_id),

    CONSTRAINT ck_act_periode    CHECK (eindmoment > startmoment),
    CONSTRAINT ck_act_capaciteit CHECK (act_capaciteit > 0),
    CONSTRAINT ck_act_zelfverwijzing CHECK (voorwaarde <> act_code AND vervolg <> act_code)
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
    
    CONSTRAINT ck_dn_geslacht CHECK (geslacht IN ('Male', 'Female')),
    CONSTRAINT ck_dn_type     CHECK (type IN ('Student', 'Medewerker', 'Extern')),
    CONSTRAINT ck_dn_geboortedatum CHECK (geboortedatum <= GETDATE()),

    CONSTRAINT ck_dn_type_velden CHECK (
       (type = 'Student'    AND studentnr IS NOT NULL AND functie IS NULL     AND organisatie IS NULL)
           OR (type = 'Medewerker' AND studentnr IS NULL     AND functie IS NOT NULL)
           OR (type = 'Extern'     AND studentnr IS NULL     AND organisatie IS NOT NULL)
       )
);

CREATE UNIQUE INDEX ux_dn_studentnr ON Deelnemer(studentnr) WHERE studentnr IS NOT NULL;

CREATE TABLE Betaling (
    betaling_id   INT IDENTITY(1,1) PRIMARY KEY,
    bet_datum     DATE NOT NULL,
    bet_ontvangen DECIMAL(10,2) NOT NULL,
    bet_vorm      VARCHAR(20) NULL,
    CONSTRAINT ck_bet_vorm      CHECK (bet_vorm IN ('Paypal', 'Wero', 'Cash')),
    CONSTRAINT ck_bet_ontvangen CHECK (bet_ontvangen > 0)
);

CREATE TABLE Aanmelding (
    act_code       INT NOT NULL,
    dnr            INT NOT NULL,
    aanm_datum     DATE NOT NULL CONSTRAINT df_aanm_datum DEFAULT (CAST(GETDATE() AS DATE)),
    aanm_status    VARCHAR(20) NOT NULL,
    wachtlijst_pos INT NULL,
    betaling_id    INT NULL,
    
    CONSTRAINT pk_aanmelding PRIMARY KEY (act_code, dnr),
    CONSTRAINT fk_aanm_act   FOREIGN KEY (act_code)    REFERENCES Activiteit(act_code),
    CONSTRAINT fk_aanm_dn    FOREIGN KEY (dnr)         REFERENCES Deelnemer(dnr),
    CONSTRAINT fk_aanm_bet   FOREIGN KEY (betaling_id) REFERENCES Betaling(betaling_id),
    -- WIJZIGING: ontbrak, casus-test "ongeldige status" kon zo niet
    CONSTRAINT ck_aanm_status CHECK (aanm_status IN ('Bevestigd', 'Wachtlijst', 'Geannuleerd')),
    CONSTRAINT ck_aanm_wl_pos CHECK (wachtlijst_pos > 0),
    -- BR: alleen wachtlijst-aanmeldingen hebben een wachtlijstpositie
    CONSTRAINT ck_aanm_wachtlijst CHECK (
        (aanm_status = 'Wachtlijst' AND wachtlijst_pos IS NOT NULL)
            OR (aanm_status <> 'Wachtlijst' AND wachtlijst_pos IS NULL)
        )
);

CREATE UNIQUE INDEX ux_aanm_betaling ON Aanmelding(betaling_id) WHERE betaling_id IS NOT NULL;

CREATE UNIQUE INDEX ux_aanm_wachtlijst ON Aanmelding(act_code, wachtlijst_pos) WHERE wachtlijst_pos IS NOT NULL;

CREATE TABLE ContactKanaal (
    dnr     INT NOT NULL,
    kanaal  VARCHAR(20) NOT NULL,
    waarde  VARCHAR(100) NOT NULL,
    
    CONSTRAINT pk_contactkanaal PRIMARY KEY (dnr, kanaal),
    CONSTRAINT fk_ck_dn FOREIGN KEY (dnr) REFERENCES Deelnemer(dnr),
    CONSTRAINT ck_ck_kanaal CHECK (kanaal IN ('Email', 'Telefoon'))
);