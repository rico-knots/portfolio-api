use Activiteiten;
    
select * from Aanmeldingen;

-- where
-- order by
-- distinct
-- top
-- like
-- between
-- in / not in
-- is null / is not null
-- cast
-- concat

-- Welke deelnemers zijn er voor activiteit "Intro Python"?
select * from Aanmeldingen where titel = 'Intro Python' order by dnr;

-- Geeft een lijst van alle activiteit zonder dubbele
select distinct titel, act_code from Aanmeldingen order by act_code;

-- Geef je top 3 ontvangen bedragen
select top 3 voornaam, achternaam, titel, act_code, bet_ontvangen from Aanmeldingen order by bet_ontvangen desc;

-- Geef alle deelnemers die een contact gegeven email hebben, en deze op het "@student.nl" domein zit.
select distinct voornaam, achternaam, contactgegevens from Aanmeldingen where contactgegevens like '%Email:%@student.nl%';

-- Geef ale deelnemers met geboortedatum tussen 1990 en 2000 inclusief
select distinct voornaam, achternaam, geboortadatum from Aanmeldingen where geboortadatum between '1990-01-01' and '2000-12-31';

-- Geef van alle activiteiten de start en eindmomenten zonder tijd, alleen datum
select distinct act_code, titel, cast(startmoment as DATE) as startmoment, cast(eindmoment as DATE) as eindmoment from Aanmeldingen;

-- Geef de hele naam van alle deelnemers van type Student of Extern
select distinct concat(voornaam, ' ', achternaam) as naam, type from Aanmeldingen where type in ('Student', 'Extern') order by type;

-- Geef alle activiteiten zonder voorwaarde
select distinct act_code, titel, voorwaarde from Aanmeldingen where voorwaarde is null;
