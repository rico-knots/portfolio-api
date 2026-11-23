CREATE DATABASE EventDesk

use EventDesk

CREATE TABLE Locatie(
                        loc_id INT IDENTITY(1,1) PRIMARY KEY,
                        loc_naam VARCHAR(100) NOT NULL,
                        loc_adres VARCHAR(100) NOT NULL UNIQUE,
                        loc_cap INT NOT NULL
);

CREATE TABLE Activiteit(
                           act_code INT IDENTITY(1,1) PRIMARY KEY,
                           titel VARCHAR(20) NOT NULL,
                           beschrijving VARCHAR(255) NOT NULL,
                           startmoment DATE NOT NULL,
                           eindmoment DATE NOT NULL,
                           act_capaciteit INT NOT NULL,
                           activiteitsvorm VARCHAR(30) NOT NULL,
                           voorwaarde INT,
                           vervolg INT,
                           loc_id INT NOT NULL,
                           FOREIGN KEY(voorwaarde) REFERENCES Activiteit(act_code),
                           FOREIGN KEY(vervolg) REFERENCES Activiteit(act_code),
                           FOREIGN KEY(loc_id) REFERENCES Locatie(loc_id)
);

CREATE TABLE Deelnemer(
                          dnr INT IDENTITY(1,1) PRIMARY KEY,
                          voornaam VARCHAR(50) NOT NULL,
                          achternaam VARCHAR(50) NOT NULL,
                          geboortedatum DATE NOT NULL,
                          geslacht VARCHAR(10) NOT NULL CHECK (geslacht IN ('Male', 'Female')),
                          adres VARCHAR(50) NOT NULL,
                          type VARCHAR(20) NOT NULL CHECK (type IN ('Student', 'Medewerker', 'Extern')),
                          studentnr INT,
                          functie VARCHAR(50),
                          organisatie VARCHAR(50)
);

CREATE TABLE Betaling(
                         betaling_id INT IDENTITY(1,1) PRIMARY KEY,
                         bet_datum DATE NOT NULL,
                         bet_onvangen DECIMAL(10,2) NOT NULL,
                         bet_vorm VARCHAR(20) CHECK (bet_vorm IN ('Paypal', 'Wero', 'Cash'))
);

CREATE TABLE Aanmelding(
                           act_code INT NOT NULL,
                           dnr INT NOT NULL,
                           aanm_datum DATE NOT NULL,
                           aanm_status VARCHAR(20) NOT NULL,
                           wachtlijst_pos INT UNIQUE,
                           betaling_id INT UNIQUE,
                           PRIMARY KEY(act_code, dnr),
                           FOREIGN KEY(act_code) REFERENCES Activiteit(act_code),
                           FOREIGN KEY(dnr) REFERENCES Deelnemer(dnr),
                           FOREIGN KEY(betaling_id) REFERENCES Betaling(betaling_id)
);

CREATE TABLE ContactKanaal(
                              dnr INT NOT NULL,
                              kanaal VARCHAR(20) NOT NULL CHECK (kanaal IN ('Email', 'Telefoon')),
                              waarde VARCHAR(100),
                              PRIMARY KEY(dnr, kanaal),
                              FOREIGN KEY(dnr) REFERENCES Deelnemer(dnr)
);   