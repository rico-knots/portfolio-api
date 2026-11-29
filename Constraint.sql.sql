use EventDesk;

-- Onbrekende verplichte waarden
-- Geboortedatum is verplicht en niet meegegeven
insert into Deelnemer (voornaam, achternaam, geslacht, adres, type, studentnr)
values ('Enrico', 'van der Arend', 'Man', 'Jacob Gerritstraat 24', 'Student', '25098527')
    
-- [2026-11-29 00:51:44:222] [23000][515] Cannot insert the value NULL into column 'geboortedatum', table 'EventDesk.dbo.Deelnemer'; column does not allow nulls. INSERT fails.

-- Een ongeldige status
-- aanm_status mag alleen "Bevestigd", "Wachtlijst", of "Geannuleerd" zijn.
-- CONSTRAINT ck_aanm_status CHECK (aanm_status IN ('Bevestigd', 'Wachtlijst', 'Geannuleerd')),
insert into Aanmelding
values (10, 2, getdate(), 'Afwachtend', 101, NULL)

-- [2026-11-29 00:51:17:325] [23000][547] The INSERT statement conflicted with the CHECK constraint "ck_aanm_status". The conflict occurred in database "EventDesk", table "dbo.Aanmelding", column 'aanm_status'.
    
-- Een dubbele unieke waarde
insert into Locatie(loc_naam, loc_adres, loc_cap)
values ('Brink Hoofdgebouw', 'Campuslaan 3, Amsterdam', 80)

-- [2026-11-29 01:02:01:781] [23000][2627] Violation of UNIQUE KEY constraint 'UQ__Locatie__D2C44327CEBB078B'. Cannot insert duplicate key in object 'dbo.Locatie'. The duplicate key value is (Campuslaan 3, Amsterdam).

-- Een verweizing naar een niet bestaande FK
insert into Activiteit (titel, beschrijving, startmoment, eindmoment, act_capaciteit, activiteitsvorm, voorwaarde, vervolg, loc_id)
values ('Database les', 'Normaliseren 101', '2026-11-02 13:45:00', '2026-11-02 17:45:00', 30, 'Workshop', null, null, 101)

-- [2026-11-29 00:58:01:345] [23000][547] The INSERT statement conflicted with the FOREIGN KEY constraint "fk_act_locatie". The conflict occurred in database "EventDesk", table "dbo.Locatie", column 'loc_id'.