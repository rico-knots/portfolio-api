
CREATE DATABASE Activiteiten;

USE Activiteiten;

CREATE TABLE Aanmeldingen (
    -- Activiteit
     act_code         VARCHAR(10)    NOT NULL,
     titel            NVARCHAR(150)  NOT NULL,
     beschrijving     NVARCHAR(500)  NOT NULL,
     startmoment      DATETIME2(0)   NOT NULL,
     eindmoment       DATETIME2(0)   NOT NULL,
     act_capaciteit   INT            NOT NULL,
     categorie        NVARCHAR(50)   NOT NULL,
     activiteitvorm   NVARCHAR(50)   NOT NULL,
     voorwaarde       VARCHAR(10)    NULL,
     vervolg          VARCHAR(10)    NULL,
     tags             NVARCHAR(200)  NULL,

     loc_naam         NVARCHAR(100)  NOT NULL,
     loc_adres        NVARCHAR(150)  NOT NULL,
     loc_capaciteit   INT            NOT NULL,

     WL_id            VARCHAR(10)    NULL,
     WL_status        NVARCHAR(20)   NULL,

     dnr              VARCHAR(10)    NOT NULL,
     voornaam         NVARCHAR(50)   NOT NULL,
     achternaam       NVARCHAR(80)   NOT NULL,
     geboortadatum    DATE           NOT NULL,
     geslacht         CHAR(1)        NOT NULL,
     adres            NVARCHAR(150)  NOT NULL,
     type             NVARCHAR(20)   NOT NULL,
     studentnr        VARCHAR(10)    NULL,
     functie          NVARCHAR(80)   NULL,
     organisatie      NVARCHAR(100)  NULL,
     contactgegevens  NVARCHAR(300)  NOT NULL,

     aanm_datum       DATE           NOT NULL,
     aanm_status      NVARCHAR(20)   NOT NULL,
     deelnamevorm     NVARCHAR(50)   NOT NULL,

     bet_datum        DATE           NULL,
     bet_ontvangen    DECIMAL(10,2)  NULL,
     bet_vorm         NVARCHAR(50)   NULL,

     CONSTRAINT PK_PlatteTabel PRIMARY KEY (act_code, dnr)
);